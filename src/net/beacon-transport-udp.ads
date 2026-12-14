--  Beacon.Transport.UDP: multicast datagram transport, desktop only.
--
--  One frame per datagram. Max_Frame (1038 bytes) fits in a single
--  Ethernet MTU, so no fragmentation handling is needed.
--  Static participant configuration (design rule 4): the group and port
--  are given at Open, nothing is discovered.
--
--  Several processes on one host can Open the same group and port: Open
--  sets SO_REUSEADDR and, where the OS has it (Linux, macOS), SO_REUSEPORT.

with GNAT.Sockets;

package Beacon.Transport.UDP is

   type UDP_Transport is limited new Transport with private;

   procedure Open
     (T     : in out UDP_Transport;
      Group : String;                 --  e.g. "239.255.0.1"
      Port  : GNAT.Sockets.Port_Type);

   procedure Close (T : in out UDP_Transport);

   overriding procedure Send
     (T : in out UDP_Transport; Frame : Wire.Byte_Array);

   --  A "connection reset" from the socket is absorbed: Count = 0, as on
   --  a timeout, and Receive_Errors goes up by one. On Windows a UDP send
   --  that drew an ICMP "port unreachable" reports that error on the next
   --  receive, although UDP has no connection. Any other Socket_Error is
   --  raised to the caller.
   overriding procedure Receive
     (T       : in out UDP_Transport;
      Frame   : out Wire.Byte_Array;
      Count   : out Natural;
      Timeout : Duration);

   --  Connection-reset errors absorbed by Receive since Open. Saturates.
   function Receive_Errors (T : UDP_Transport) return Natural;

private

   type UDP_Transport is limited new Transport with record
      Socket       : GNAT.Sockets.Socket_Type := GNAT.Sockets.No_Socket;
      Group        : GNAT.Sockets.Sock_Addr_Type;
      --  Created once in Open and reused by every Receive (Task 4.3).
      Selector     : GNAT.Sockets.Selector_Type;
      Has_Selector : Boolean := False;
      Errors       : Natural := 0;
   end record;

end Beacon.Transport.UDP;
