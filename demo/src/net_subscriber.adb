--  Network demo, receiving side.
--     net_subscriber [group] [port] [seconds] [count] [drop_every]
--     defaults        239.255.0.1 5000 30 0 0
--  Run net_publisher in another process with the same group and port, in
--  either order. Readings arrive on port; commands leave on port + 1.
--
--  The application subscribes to the LOCAL topic exactly as in the
--  in-process demo. The bridge is the only thing that knows a network
--  exists. Sends Start until readings arrive, prints every 500 ms, and
--  sends Stop when the readings end or after Seconds.
--
--  With Count 0 it only listens. Otherwise it expects exactly the readings
--  1 .. Count, less every Nth if the publisher was given drop_every N,
--  and checks every counter. Exit status: 0 if all is as expected, 2 if
--  not. See Net_Demo.

with Ada.Command_Line;       use Ada.Command_Line;
with Ada.Real_Time;          use Ada.Real_Time;
with Ada.Text_IO;            use Ada.Text_IO;
with Beacon;                 use Beacon;
with Beacon.Bridge;
with Beacon.Topic.Timed;
with Beacon.Transport.UDP;
with GNAT.Sockets;
with Net_Demo;               use Net_Demo;
with Telemetry;              use Telemetry;
with Telemetry.Codecs;       use Telemetry.Codecs;

procedure Net_Subscriber is

   package Temperature_Bridge is new Beacon.Bridge
     (Local       => Temperature_Topic,
      Topic_Id    => Temperature_Topic_Id,
      Serialize   => Serialize_Reading,
      Deserialize => Deserialize_Reading);

   package Command_Bridge is new Beacon.Bridge
     (Local       => Command_Topic,
      Topic_Id    => Command_Topic_Id,
      Serialize   => Serialize_Command,
      Deserialize => Deserialize_Command,
      Egress_Mode => Reliable);

   package Temperature_Timed is new Temperature_Topic.Timed;

   Group : constant String := (if Argument_Count >= 1 then Argument (1) else Default_Group);
   Port  : constant GNAT.Sockets.Port_Type :=
     (if Argument_Count >= 2 then GNAT.Sockets.Port_Type'Value (Argument (2))
      else Default_Port);
   Secs  : constant Positive :=
     (if Argument_Count >= 3 then Positive'Value (Argument (3)) else 30);
   Count : constant Natural :=
     (if Argument_Count >= 4 then Natural'Value (Argument (4)) else 0);
   Drop_Every : constant Drop_Interval :=
     (if Argument_Count >= 5 then Drop_Interval'Value (Argument (5)) else 0);

   Reading_Net : aliased Beacon.Transport.UDP.UDP_Transport;
   Command_Net : aliased Beacon.Transport.UDP.UDP_Transport;

   Sub       : aliased Temperature_Topic.Subscriber (Best_Effort);
   Commander : Command_Topic.Publisher;

   Seen  : Natural := 0;
   Last  : Natural := 0;   --  highest sequence so far
   Wrong : Natural := 0;   --  a value not as sent, a repeat, or out of order

   --  Seen = expected and Wrong = 0 together mean that every reading came
   --  exactly once: the sequences only rise, and none is above Count.
   procedure Take (R : Reading);
   procedure Take (R : Reading) is
   begin
      Seen := Seen + 1;
      if R.Sequence <= Last
        or else (Count > 0 and then R.Sequence > Count)
        or else R /= Expected_Reading (R.Sequence)
      then
         Wrong := Wrong + 1;
      end if;
      Last := Natural'Max (Last, R.Sequence);
   end Take;

   procedure Order (Kind : Command_Kind);
   procedure Order (Kind : Command_Kind) is
   begin
      Command_Topic.Publish (Commander, (Kind => Kind, Target => Sensor));
   end Order;

   procedure Listen;
   procedure Listen is
      Deadline     : constant Time := Clock + Seconds (Secs);
      Next_Start   : Time := Clock;
      Next_Report  : Time := Clock + Milliseconds (500);
      Last_Arrival : Time := Clock;
      R            : Reading;
      Got          : Boolean;
   begin
      while Clock < Deadline loop
         if Seen = 0 and then Clock >= Next_Start then
            Order (Start);
            Next_Start := Clock + Start_Period;
         end if;

         Temperature_Timed.Receive (Sub, R, Milliseconds (20), Got);
         if Got then
            Take (R);
            Last_Arrival := Clock;
            exit when Count > 0 and then Last >= Count;
         elsif Seen > 0 and then Clock - Last_Arrival > Quiet_Limit then
            exit;
         end if;

         if Clock >= Next_Report then
            Put_Line ("  received" & Seen'Image & ", last seq" & Last'Image
                      & ", dropped locally" & Temperature_Topic.Dropped (Sub)'Image
                      & ", rejected frames" & Temperature_Bridge.Rejected_Frames'Image
                      & ", sequence gaps" & Temperature_Bridge.Sequence_Gaps'Image);
            Next_Report := Next_Report + Milliseconds (500);
         end if;
      end loop;
   end Listen;

   --  Ends the bridge tasks. Without it the program never exits.
   procedure Close_All;
   procedure Close_All is
   begin
      Temperature_Bridge.Shutdown;
      Command_Bridge.Shutdown;
      Beacon.Transport.UDP.Close (Reading_Net);
      Beacon.Transport.UDP.Close (Command_Net);
   end Close_All;

   --  What Count readings look like with every Drop_Every-th frame lost.
   Lost : constant Natural := (if Drop_Every = 0 then 0 else Count / Drop_Every);
   --  Losing the very last frame leaves no gap: nothing follows it.
   Gaps : constant Natural :=
     (if Lost > 0 and then Count mod Drop_Every = 0 then Lost - 1 else Lost);

begin
   Beacon.Transport.UDP.Open (Reading_Net, Group, Port);
   Beacon.Transport.UDP.Open (Command_Net, Group, Command_Port (Port));
   Temperature_Topic.Create_Subscriber (Sub);
   Temperature_Bridge.Start_Ingress (Reading_Net'Access);
   Command_Bridge.Start_Egress (Command_Net'Access);
   Command_Topic.Create_Publisher (Commander);
   Put_Line ("net_subscriber: listening on " & Group & ":" & Port'Image);

   Listen;
   --  Nothing answers a Stop, so send it more than once.
   for I in 1 .. 3 loop
      Order (Stop);
      delay 0.05;
   end loop;
   Close_All;

   Put_Line ("net_subscriber: done," & Seen'Image & " readings, last seq" & Last'Image
             & "," & Temperature_Bridge.Sequence_Gaps'Image & " sequence gaps");
   if Count > 0 then
      Check ("readings received", Seen, Count - Lost);
      Check ("readings wrong, repeated or out of order", Wrong, 0);
      Check ("sequence gaps", Temperature_Bridge.Sequence_Gaps, Gaps);
      Check ("frames rejected", Temperature_Bridge.Rejected_Frames, 0);
      Check ("receive failures", Temperature_Bridge.Ingress_Failures, 0);
      Check ("readings dropped locally", Temperature_Topic.Dropped (Sub), 0);
      Check ("commands that failed to send", Command_Bridge.Egress_Failures, 0);
      Verdict ("net_subscriber");
   end if;

exception
   when others =>
      Close_All;
      raise;
end Net_Subscriber;
