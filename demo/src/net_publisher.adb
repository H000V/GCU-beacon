--  Network demo, sending side.
--     net_publisher [group] [port] [count] [drop_every]
--     defaults       239.255.0.1 5000 200 0
--  Run net_subscriber in another process with the same group and port, in
--  either order. Readings leave on port; commands arrive on port + 1.
--
--  Waits for a Start command, publishes Count readings at 1 kHz through a
--  Best_Effort egress bridge, then waits for Stop. A Stop that comes
--  earlier ends the readings early. With drop_every N, every Nth frame is
--  lost on purpose, for the subscriber to detect.
--
--  Exit status: 0 if both commands came and neither direction lost
--  anything by accident, 2 if not. See Net_Demo.

with Ada.Command_Line;       use Ada.Command_Line;
with Ada.Real_Time;          use Ada.Real_Time;
with Ada.Text_IO;            use Ada.Text_IO;
with Beacon;                 use Beacon;
with Beacon.Bridge;
with Beacon.Topic.Timed;
with Beacon.Transport.Lossy;
with Beacon.Transport.UDP;
with GNAT.Sockets;
with Net_Demo;               use Net_Demo;
with Telemetry;              use Telemetry;
with Telemetry.Codecs;       use Telemetry.Codecs;

procedure Net_Publisher is

   package Temperature_Bridge is new Beacon.Bridge
     (Local       => Temperature_Topic,
      Topic_Id    => Temperature_Topic_Id,
      Serialize   => Serialize_Reading,
      Deserialize => Deserialize_Reading,
      Egress_Mode => Best_Effort);

   package Command_Bridge is new Beacon.Bridge
     (Local       => Command_Topic,
      Topic_Id    => Command_Topic_Id,
      Serialize   => Serialize_Command,
      Deserialize => Deserialize_Command);

   package Command_Timed is new Command_Topic.Timed;

   Group : constant String := (if Argument_Count >= 1 then Argument (1) else Default_Group);
   Port  : constant GNAT.Sockets.Port_Type :=
     (if Argument_Count >= 2 then GNAT.Sockets.Port_Type'Value (Argument (2))
      else Default_Port);
   Count : constant Positive :=
     (if Argument_Count >= 3 then Positive'Value (Argument (3)) else 200);
   Drop_Every : constant Drop_Interval :=
     (if Argument_Count >= 4 then Drop_Interval'Value (Argument (4)) else 0);

   Reading_Net : aliased Beacon.Transport.UDP.UDP_Transport;
   Command_Net : aliased Beacon.Transport.UDP.UDP_Transport;
   Reading_Out : aliased Beacon.Transport.Lossy.Lossy_Transport
                   (Reading_Net'Access, Drop_Every);

   Pub      : Temperature_Topic.Publisher;
   Commands : aliased Command_Topic.Subscriber (Reliable);

   Started : Boolean := False;
   Stopped : Boolean := False;
   Sent    : Natural := 0;

   procedure Obey (C : Command);
   procedure Obey (C : Command) is
   begin
      if C.Target = Sensor then
         case C.Kind is
            when Start => Started := True;
            --  Before any Start it is left over from an earlier run.
            when Stop  => Stopped := Started;
            when Reset => null;
         end case;
      end if;
   end Obey;

   subtype Awaited is Command_Kind range Start .. Stop;

   --  Obeys commands until Kind has been heard or Limit has passed.
   procedure Wait_For (Kind : Awaited; Limit : Time_Span);
   procedure Wait_For (Kind : Awaited; Limit : Time_Span) is
      Give_Up : constant Time := Clock + Limit;
      C       : Command;
      Got     : Boolean;
   begin
      while not (case Kind is when Start => Started, when Stop => Stopped)
        and then Clock < Give_Up
      loop
         Command_Timed.Receive (Commands, C, Milliseconds (100), Got);
         if Got then
            Obey (C);
         end if;
      end loop;
   end Wait_For;

   --  1 kHz against absolute times. A delay of 1 ms would do on Linux, but
   --  on Windows it lasts a whole timer tick, about 15 ms. The readings
   --  missed in a tick go out together after it. Max_Late bounds that
   --  burst to 16, so a longer stall here slows the stream. The egress
   --  queue (128 readings) holds several bursts, for when sending stalls.
   procedure Publish_Readings;
   procedure Publish_Readings is
      Period   : constant Time_Span := Milliseconds (1);
      Max_Late : constant Time_Span := Milliseconds (16);
      Begun    : constant Time := Clock;
      Next     : Time := Begun;
      C        : Command;
      Got      : Boolean;
      Elapsed  : Duration;
   begin
      for Seq in 1 .. Count loop
         Temperature_Topic.Publish (Pub, Expected_Reading (Seq));
         Sent := Seq;
         Command_Topic.Try_Receive (Commands, C, Got);
         if Got then
            Obey (C);
         end if;
         exit when Stopped;
         Next := Next + Period;
         if Clock - Next > Max_Late then
            Next := Clock - Max_Late;
         end if;
         delay until Next;
      end loop;
      Elapsed := To_Duration (Clock - Begun);
      Put_Line ("net_publisher: published" & Sent'Image & " readings"
                & (if Sent < Count then ", stopped early" else "")
                & (if Elapsed > 0.0
                   then "," & Integer (Float (Sent) / Float (Elapsed))'Image & " per second"
                   else ""));
   end Publish_Readings;

   --  Ends the bridge tasks. Without it the program never exits.
   procedure Close_All;
   procedure Close_All is
   begin
      Temperature_Bridge.Shutdown;
      Command_Bridge.Shutdown;
      Beacon.Transport.UDP.Close (Reading_Net);
      Beacon.Transport.UDP.Close (Command_Net);
   end Close_All;

begin
   Beacon.Transport.UDP.Open (Reading_Net, Group, Port);
   Beacon.Transport.UDP.Open (Command_Net, Group, Command_Port (Port));
   Command_Topic.Create_Subscriber (Commands);
   Temperature_Bridge.Start_Egress (Reading_Out'Access);
   Command_Bridge.Start_Ingress (Command_Net'Access);
   Temperature_Topic.Create_Publisher (Pub);

   Put_Line ("net_publisher: " & Group & ":" & Port'Image & ","
             & Count'Image & " readings, waiting for Start");
   Wait_For (Start, Start_Limit);
   if Started then
      Publish_Readings;
      Wait_For (Stop, Stop_Limit);
   end if;
   Close_All;

   if Drop_Every > 0 then
      Put_Line ("  lost on purpose:" & Reading_Out.Dropped_Frames'Image & " frames");
   end if;
   Check (Started, "Start received");
   Check (Stopped, "Stop received");
   Check ("readings dropped before the wire", Temperature_Bridge.Egress_Drops, 0);
   Check ("readings that failed to send", Temperature_Bridge.Egress_Failures, 0);
   Check ("command sequence gaps", Command_Bridge.Sequence_Gaps, 0);
   Check ("command frames rejected", Command_Bridge.Rejected_Frames, 0);
   Check ("commands dropped on arrival", Command_Bridge.Ingress_Drops, 0);
   Check ("command receive failures", Command_Bridge.Ingress_Failures, 0);
   Verdict ("net_publisher");

exception
   when others =>
      Close_All;
      raise;
end Net_Publisher;
