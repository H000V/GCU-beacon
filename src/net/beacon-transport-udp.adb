with Ada.Streams;     use Ada.Streams;

--  System.OS_Constants is the GNAT unit that holds each target's socket
--  constants. It is internal, but it is the one place that knows whether
--  this OS has SO_REUSEPORT and what its value is.
pragma Warnings (Off, "* is an internal GNAT unit");
pragma Warnings (Off, "use of this unit is non-portable*");
with System.OS_Constants;
pragma Warnings (On, "* is an internal GNAT unit");
pragma Warnings (On, "use of this unit is non-portable*");

package body Beacon.Transport.UDP is

   use GNAT.Sockets;

   --  -1 on targets without SO_REUSEPORT (Windows).
   SO_REUSEPORT : constant := System.OS_Constants.SO_REUSEPORT;

   --  Lets another process on this host bind the same group and port.
   --  SO_REUSEADDR is enough on Windows and Linux for multicast; macOS
   --  and the BSDs also need SO_REUSEPORT, or the second Open fails with
   --  "Address already in use". Linux accepts it too.
   procedure Allow_Port_Sharing (S : Socket_Type);
   procedure Allow_Port_Sharing (S : Socket_Type) is
   begin
      Set_Socket_Option (S, Socket_Level, (Reuse_Address, True));
      pragma Warnings (Off, "condition is always*");
      if SO_REUSEPORT /= -1 then
         Set_Socket_Option
           (S, Socket_Level,
            (Name => Generic_Option, Optname => SO_REUSEPORT, Optval => 1));
      end if;
      pragma Warnings (On, "condition is always*");
   end Allow_Port_Sharing;

   ----------
   -- Open --
   ----------

   procedure Open
     (T     : in out UDP_Transport;
      Group : String;
      Port  : Port_Type)
   is
      Any : constant Sock_Addr_Type :=
        (Family => Family_Inet, Addr => Any_Inet_Addr, Port => Port);
   begin
      T.Group  := (Family => Family_Inet, Addr => Inet_Addr (Group), Port => Port);
      T.Errors := 0;
      Create_Socket (T.Socket, Family_Inet, Socket_Datagram);

      --  From here on a failure must not leak the socket (or the
      --  selector): undo whatever was set up, then re-raise.
      begin
         Allow_Port_Sharing (T.Socket);
         Bind_Socket (T.Socket, Any);
         Set_Socket_Option
           (T.Socket, IP_Protocol_For_IP_Level,
            (Add_Membership, Inet_Addr (Group), Any_Inet_Addr));
         Set_Socket_Option (T.Socket, IP_Protocol_For_IP_Level, (Multicast_TTL, 1));
         Set_Socket_Option (T.Socket, IP_Protocol_For_IP_Level, (Multicast_Loop, True));
         Create_Selector (T.Selector);
         T.Has_Selector := True;
      exception
         when others =>
            Close (T);
            raise;
      end;
   end Open;

   -----------
   -- Close --
   -----------

   procedure Close (T : in out UDP_Transport) is
   begin
      if T.Has_Selector then
         Close_Selector (T.Selector);
         T.Has_Selector := False;
      end if;
      if T.Socket /= No_Socket then
         Close_Socket (T.Socket);
         T.Socket := No_Socket;
      end if;
   end Close;

   ----------
   -- Send --
   ----------

   --  Byte and Stream_Element are both 8-bit, unpadded, alignment 1, so a
   --  Byte_Array can be viewed as a Stream_Element_Array in place. One
   --  overlay, no copy.
   overriding procedure Send
     (T : in out UDP_Transport; Frame : Wire.Byte_Array)
   is
   begin
      if Frame'Length = 0 then
         return;
      end if;
      declare
         E : constant Stream_Element_Array
               (1 .. Stream_Element_Offset (Frame'Length))
           with Import, Address => Frame (Frame'First)'Address;
         Last : Stream_Element_Offset;
      begin
         Send_Socket (T.Socket, E, Last, T.Group);
      end;
   end Send;

   -------------
   -- Receive --
   -------------

   overriding procedure Receive
     (T       : in out UDP_Transport;
      Frame   : out Wire.Byte_Array;
      Count   : out Natural;
      Timeout : Duration)
   is
      R, W   : Socket_Set_Type;
      Status : Selector_Status;
   begin
      Count := 0;
      if Frame'Length = 0 then
         return;
      end if;

      Set (R, T.Socket);
      Check_Selector (T.Selector, R, W, Status, Timeout);
      Empty (R);
      if Status /= Completed then
         return;
      end if;

      --  Receive straight into the caller's Frame, viewed as stream
      --  elements (same overlay as Send).
      declare
         E : Stream_Element_Array (1 .. Stream_Element_Offset (Frame'Length))
           with Import, Address => Frame (Frame'First)'Address;
         Last : Stream_Element_Offset;
         From : Sock_Addr_Type;
      begin
         Receive_Socket (T.Socket, E, Last, From);
         Count := Natural (Last);
      exception
         when X : Socket_Error =>
            if Resolve_Exception (X) /= Connection_Reset_By_Peer then
               raise;
            end if;
            if T.Errors < Natural'Last then
               T.Errors := T.Errors + 1;
            end if;
      end;
   end Receive;

   --------------------
   -- Receive_Errors --
   --------------------

   function Receive_Errors (T : UDP_Transport) return Natural is (T.Errors);

end Beacon.Transport.UDP;
