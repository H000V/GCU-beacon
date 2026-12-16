--  Net_Demo: what net_publisher and net_subscriber agree on, and how each
--  one judges its own run.
--
--     net_publisher                                   net_subscriber
--     Temperature_Topic  ~~ readings, Port ~~~~~~~~>  Temperature_Topic
--     Command_Topic     <~~ Start, Stop, Port + 1 ~~  Command_Topic
--
--  1. The subscriber sends Start every Start_Period until a reading
--     arrives. A Start sent before the publisher exists is lost; a later
--     one is not.
--  2. The publisher sends nothing before it hears Start, so it cannot
--     publish to nobody, and either program can be started first.
--  3. The subscriber sends Stop when it has the last reading, when the
--     readings have ended, or when its time is up. Stop ends the publisher.
--
--  Each topic has a port of its own. A multicast socket also hears the
--  frames its own process sends, so on a shared port each ingress would
--  count the other topic's frames as rejected.
--
--  One net_subscriber at a time: a second one would be a second writer on
--  the command topic.

with Ada.Command_Line;
with Ada.Real_Time; use Ada.Real_Time;
with GNAT.Sockets;
with Telemetry;     use Telemetry;

package Net_Demo is

   Default_Group : constant String := "239.255.0.1";
   Default_Port  : constant GNAT.Sockets.Port_Type := 5000;

   use type GNAT.Sockets.Port_Type;

   --  Raises Constraint_Error if Readings_Port is the last port.
   function Command_Port
     (Readings_Port : GNAT.Sockets.Port_Type) return GNAT.Sockets.Port_Type
   is (Readings_Port + 1);

   --  The sensor the readings come from and the commands are for.
   Sensor : constant Sensor_Id := 7;

   --  Reading number Sequence, counted from 1. The subscriber compares
   --  what arrives with this, so a wrong value is noticed too.
   function Expected_Reading (Sequence : Positive) return Reading is
     (Sensor      => Sensor,
      Sequence    => Sequence,
      Temperature => Float (Sequence) / 10.0);

   --  Every Nth frame lost on purpose; 0 for none. Not 1: with nothing
   --  arriving, there would be no loss to detect.
   subtype Drop_Interval is Natural
     with Static_Predicate => Drop_Interval /= 1;

   Start_Period : constant Time_Span := Milliseconds (100);

   --  The subscriber takes the readings to have ended after this long
   --  without one. Only needed when the last reading is lost.
   Quiet_Limit : constant Time_Span := Seconds (2);

   --  How long the publisher waits for each command. The wait for Stop
   --  must be longer than Quiet_Limit.
   Start_Limit : constant Time_Span := Seconds (30);
   Stop_Limit  : constant Time_Span := Seconds (10);

   ---------------------------------------------------------------------
   --  Checks
   ---------------------------------------------------------------------

   --  Exit status of a run that finished and failed a check. Not 1, which
   --  is what GNAT uses for an unhandled exception: a test that expects a
   --  failed check must not take a crash for one.
   Check_Failed : constant Ada.Command_Line.Exit_Status := 2;

   --  Prints one line, and remembers a failure.
   procedure Check (Cond : Boolean; Name : String);
   procedure Check (Name : String; Got, Want : Natural);

   --  Prints the verdict on every Check so far, and sets the exit status
   --  to Check_Failed if one failed. Program is the name to print.
   procedure Verdict (Program : String);

end Net_Demo;
