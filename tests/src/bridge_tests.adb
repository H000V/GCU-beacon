--  Tests for Beacon.Transport.Loopback, Beacon.Transport.Lossy and for
--  Beacon.Bridge running over them (Tasks 4.2b, 4.4 and 4.5). One process
--  and no sockets: egress and ingress meet in an in-memory frame queue, so
--  every bridge counter is checked exactly.
--
--  Each bridge test declares its own Topic and Bridge instances, because
--  the registry lock and the Publisher slot last as long as the instance.
--  The queues in each test are deep enough that nothing can be dropped
--  whatever the task timing, so the expected counts do not depend on the
--  scheduler. Every wait has a deadline, and a watchdog fails the run if
--  a bridge task hangs, so a broken bridge fails a check instead of
--  stalling CI.

with Ada.Assertions;
with Ada.Command_Line;
with Ada.Real_Time;   use Ada.Real_Time;
with Ada.Text_IO;     use Ada.Text_IO;
with GNAT.OS_Lib;
with GNAT.Sockets;
with Interfaces;      use Interfaces;
with System;
with Beacon;          use Beacon;
with Beacon.Bridge;
with Beacon.Topic.Timed;
with Beacon.Transport.Loopback;
with Beacon.Transport.Lossy;
with Beacon.Wire;     use Beacon.Wire;

procedure Bridge_Tests is

   Failures : Natural := 0;

   procedure Check (Cond : Boolean; Name : String);
   procedure Check (Cond : Boolean; Name : String) is
   begin
      if Cond then
         Put_Line ("  ok    " & Name);
      else
         Put_Line ("  FAIL  " & Name);
         Failures := Failures + 1;
      end if;
   end Check;

   --  Long enough that a passing run never reaches it, short enough that
   --  a failing one does not stall CI.
   Wait_Limit : constant Duration  := 5.0;
   Wait_Span  : constant Time_Span := To_Time_Span (Wait_Limit);

   ---------------------------------------------------------------------
   --  Watchdog: a hung bridge task must fail the run, not hang CI.
   ---------------------------------------------------------------------

   task Watchdog is
      entry Arm (Limit : Duration);
      entry Disarm;
   end Watchdog;

   task body Watchdog is
      Deadline : Duration := 0.0;
   begin
      select
         accept Arm (Limit : Duration) do
            Deadline := Limit;
         end Arm;
      or
         terminate;
      end select;
      select
         accept Disarm;
      or
         delay Deadline;
         Put_Line ("  FAIL  watchdog: not finished after" & Integer (Deadline)'Image
                   & " s (a bridge task did not stop)");
         GNAT.OS_Lib.OS_Exit (1);
      end select;
   end Watchdog;

   ---------------------------------------------------------------------
   --  Message type and codec
   ---------------------------------------------------------------------

   --  One 32-bit value in network byte order. The codec is an overlay,
   --  as in the demo (design rule 6). Alignment 1 lets the overlay sit
   --  at any byte of the bridge's buffers.
   type Sample is record
      Value : Unsigned_32;
   end record
     with Size                 => 32,
          Alignment            => 1,
          Bit_Order            => System.High_Order_First,
          Scalar_Storage_Order => System.High_Order_First;
   for Sample use record
      Value at 0 range 0 .. 31;
   end record;

   Sample_Bytes : constant := 4;

   --  Sample has Scalar_Storage_Order High_Order_First; the byte array
   --  has none. The overlay is the conversion.
   pragma Warnings (Off, "overlay changes scalar storage order");

   procedure Serialize
     (Msg    : Sample;
      Buffer : out Byte_Array;
      Last   : out Natural);
   procedure Serialize
     (Msg    : Sample;
      Buffer : out Byte_Array;
      Last   : out Natural)
   is
      Overlay : Sample with Import, Address => Buffer (Buffer'First)'Address;
   begin
      Buffer := [others => 0];
      Overlay := Msg;
      Last := Buffer'First + Sample_Bytes - 1;
   end Serialize;

   --  Valid only for exactly Sample_Bytes bytes.
   procedure Deserialize
     (Buffer : Byte_Array;
      Msg    : out Sample;
      Valid  : out Boolean);
   procedure Deserialize
     (Buffer : Byte_Array;
      Msg    : out Sample;
      Valid  : out Boolean)
   is
   begin
      Msg := (Value => 0);
      Valid := Buffer'Length = Sample_Bytes;
      if Valid then
         declare
            Overlay : Sample with Import, Address => Buffer (Buffer'First)'Address;
         begin
            Msg := Overlay;
         end;
      end if;
   end Deserialize;

   pragma Warnings (On, "overlay changes scalar storage order");

   Our_Topic   : constant Topic_Id_Type := 7;
   Other_Topic : constant Topic_Id_Type := 8;

   package Link is new Beacon.Transport.Loopback (Depth => 64);

   --  Sends one frame on Net as a remote egress would.
   procedure Inject
     (Net   : in out Beacon.Transport.Transport'Class;
      Topic : Topic_Id_Type;
      Seq   : Sequence_Type;
      Value : Unsigned_32);
   procedure Inject
     (Net   : in out Beacon.Transport.Transport'Class;
      Topic : Topic_Id_Type;
      Seq   : Sequence_Type;
      Value : Unsigned_32)
   is
      Payload : Byte_Array (1 .. Max_Payload);
      PL      : Natural;
      Frame   : Byte_Array (1 .. Max_Frame);
      Last    : Natural;
   begin
      Serialize ((Value => Value), Payload, PL);
      Encode (Topic, Seq, Payload (1 .. PL), Frame, Last);
      Net.Send (Frame (1 .. Last));
   end Inject;

   ---------------------------------------------------------------------
   --  Fault injection, for the Task 4.4 bridge fixes
   ---------------------------------------------------------------------

   package Faults is

      --  An inner loopback that raises Socket_Error where it is told to,
      --  and records what the bridge does with it.
      type Faulty_Transport is limited new Beacon.Transport.Transport with record
         Inner : Link.Loopback_Transport;

         --  Receive: after Fail_After frames, the next Fail_Times calls
         --  raise.
         Fail_After : Natural := Natural'Last;
         Fail_Times : Natural := 0;
         --  Send: this call raises (1 is the first). 0 for none.
         Fail_Send  : Natural := 0;

         --  Each is written by one task only.
         Received   : Natural := 0;
         Raised     : Natural := 0     with Atomic;
         Receives   : Natural := 0     with Atomic;
         Sends      : Natural := 0     with Atomic;
         --  True while ingress is inside Receive.
         Receiving  : Boolean := False with Atomic;
      end record;

      overriding procedure Send
        (T : in out Faulty_Transport; Frame : Byte_Array);

      overriding procedure Receive
        (T       : in out Faulty_Transport;
         Frame   : out Byte_Array;
         Count   : out Natural;
         Timeout : Duration);

   end Faults;

   package body Faults is

      overriding procedure Send
        (T : in out Faulty_Transport; Frame : Byte_Array) is
      begin
         T.Sends := T.Sends + 1;
         if T.Sends = T.Fail_Send then
            raise GNAT.Sockets.Socket_Error with "injected send fault";
         end if;
         T.Inner.Send (Frame);
      end Send;

      overriding procedure Receive
        (T       : in out Faulty_Transport;
         Frame   : out Byte_Array;
         Count   : out Natural;
         Timeout : Duration) is
      begin
         T.Receives := T.Receives + 1;
         Count := 0;
         if T.Received >= T.Fail_After and then T.Raised < T.Fail_Times then
            T.Raised := T.Raised + 1;
            raise GNAT.Sockets.Socket_Error with "injected receive fault";
         end if;
         T.Receiving := True;
         T.Inner.Receive (Frame, Count, Timeout);
         T.Receiving := False;
         if Count > 0 then
            T.Received := T.Received + 1;
         end if;
      end Receive;

   end Faults;

   ---------------------------------------------------------------------
   --  A transport too slow for its publisher, for Egress_Drops (Task 4.5)
   ---------------------------------------------------------------------

   package Gates is

      protected type Gate is
         procedure Open;
         entry Pass;
         --  True while a task waits in Pass.
         function Is_Waiting return Boolean;
      private
         Opened : Boolean := False;
      end Gate;

      --  An inner loopback whose Send blocks until the gate is opened.
      type Gated_Transport is limited new Beacon.Transport.Transport with record
         Inner : Link.Loopback_Transport;
         Door  : Gate;
      end record;

      overriding procedure Send
        (T : in out Gated_Transport; Frame : Byte_Array);

      overriding procedure Receive
        (T       : in out Gated_Transport;
         Frame   : out Byte_Array;
         Count   : out Natural;
         Timeout : Duration);

   end Gates;

   package body Gates is

      protected body Gate is

         procedure Open is
         begin
            Opened := True;
         end Open;

         entry Pass when Opened is
         begin
            null;
         end Pass;

         function Is_Waiting return Boolean is (Pass'Count > 0);

      end Gate;

      overriding procedure Send
        (T : in out Gated_Transport; Frame : Byte_Array) is
      begin
         T.Door.Pass;
         T.Inner.Send (Frame);
      end Send;

      overriding procedure Receive
        (T       : in out Gated_Transport;
         Frame   : out Byte_Array;
         Count   : out Natural;
         Timeout : Duration) is
      begin
         T.Inner.Receive (Frame, Count, Timeout);
      end Receive;

   end Gates;

   --  A codec that raises on one value, as a user's might.
   Poison : constant Unsigned_32 := 16#DEAD_BEEF#;

   procedure Serialize_Or_Raise
     (Msg    : Sample;
      Buffer : out Byte_Array;
      Last   : out Natural);
   procedure Serialize_Or_Raise
     (Msg    : Sample;
      Buffer : out Byte_Array;
      Last   : out Natural) is
   begin
      if Msg.Value = Poison then
         raise Constraint_Error with "injected Serialize fault";
      end if;
      Serialize (Msg, Buffer, Last);
   end Serialize_Or_Raise;

   procedure Deserialize_Or_Raise
     (Buffer : Byte_Array;
      Msg    : out Sample;
      Valid  : out Boolean);
   procedure Deserialize_Or_Raise
     (Buffer : Byte_Array;
      Msg    : out Sample;
      Valid  : out Boolean) is
   begin
      Deserialize (Buffer, Msg, Valid);
      if Msg.Value = Poison then
         raise Constraint_Error with "injected Deserialize fault";
      end if;
   end Deserialize_Or_Raise;

   ---------------------------------------------------------------------
   --  Beacon.Transport.Loopback
   ---------------------------------------------------------------------

   procedure Loopback_Tests;
   procedure Loopback_Tests is
      Net   : Link.Loopback_Transport;
      Frame : Byte_Array (1 .. Max_Frame);
      Count : Natural;
      Start : Time;

      A : constant Byte_Array := [1, 2, 3];
      B : constant Byte_Array := [1 => 16#FF#];
      C : constant Byte_Array (1 .. Max_Frame) := [others => 16#5A#];
   begin
      Put_Line ("Beacon.Transport.Loopback");

      Net.Receive (Frame, Count, 0.0);
      Check (Count = 0, "loopback: empty, zero timeout returns Count = 0");

      Start := Clock;
      Net.Receive (Frame, Count, 0.04);
      Check (Count = 0, "loopback: empty, 40 ms timeout returns Count = 0");
      Check (Clock - Start >= Milliseconds (35),
             "loopback: empty, waited for the timeout (>= 35 ms)");

      Net.Send (A);
      Net.Send (B);
      Net.Send (C);
      Net.Receive (Frame, Count, 0.0);
      Check (Count = 3 and then Frame (1 .. 3) = A,
             "loopback: the first frame sent comes out first, bytes intact");
      Net.Receive (Frame, Count, 0.0);
      Check (Count = 1 and then Frame (1 .. 1) = B, "loopback: then the second");
      Net.Receive (Frame, Count, 0.0);
      Check (Count = Max_Frame and then Frame = C,
             "loopback: a frame of Max_Frame bytes passes whole");
      Net.Receive (Frame, Count, 0.0);
      Check (Count = 0, "loopback: each frame is received once");

      Net.Send (A);
      Start := Clock;
      Net.Receive (Frame, Count, Wait_Limit);
      Check (Count = 3 and then Clock - Start < Milliseconds (100),
             "loopback: a waiting frame is returned without waiting (< 100 ms)");

      declare
         task Sender;
         task body Sender is
         begin
            delay 0.05;
            Net.Send (B);
         end Sender;
      begin
         Start := Clock;
         Net.Receive (Frame, Count, Wait_Limit);
         Check (Count = 1 and then Frame (1 .. 1) = B,
                "loopback: a blocked Receive gets a frame another task sends");
         Check (Clock - Start < Wait_Span,
                "loopback: and returns before its timeout");
      end;

      Check (Net.Dropped_Frames = 0, "loopback: nothing dropped below Depth");
   end Loopback_Tests;

   procedure Bound_Tests;
   procedure Bound_Tests is
      package Small is new Beacon.Transport.Loopback (Depth => 3);
      Net   : Small.Loopback_Transport;
      Frame : Byte_Array (1 .. Max_Frame);
      Count : Natural;
   begin
      for V in Byte range 1 .. 5 loop
         Net.Send ([1 => V]);
      end loop;
      Check (Net.Dropped_Frames = 2,
             "loopback: Depth 3, five sends, the two that did not fit are counted");
      for V in Byte range 1 .. 3 loop
         Net.Receive (Frame, Count, 0.0);
         Check (Count = 1 and then Frame (1) = V,
                "loopback: full queue keeps the oldest, frame" & V'Image);
      end loop;
      Net.Receive (Frame, Count, 0.0);
      Check (Count = 0, "loopback: the dropped frames never arrive");
   end Bound_Tests;

   ---------------------------------------------------------------------
   --  Beacon.Transport.Lossy
   ---------------------------------------------------------------------

   procedure Lossy_Tests;
   procedure Lossy_Tests is
      Net   : aliased Link.Loopback_Transport;
      Third : Beacon.Transport.Lossy.Lossy_Transport (Net'Access, Drop_Every => 3);
      None  : Beacon.Transport.Lossy.Lossy_Transport (Net'Access, Drop_Every => 0);
      Every : Beacon.Transport.Lossy.Lossy_Transport (Net'Access, Drop_Every => 1);

      Frame     : Byte_Array (1 .. Max_Frame);
      Count     : Natural;
      Survivors : constant Byte_Array := [1, 2, 4, 5, 7, 8, 10];
      As_Told   : Boolean := True;
      Passed    : Natural := 0;
   begin
      Put_Line ("Beacon.Transport.Lossy");

      for V in Byte range 1 .. 10 loop
         Third.Send ([1 => V]);
      end loop;
      for V of Survivors loop
         Third.Receive (Frame, Count, 0.0);
         As_Told := As_Told and then Count = 1 and then Frame (1) = V;
      end loop;
      Check (As_Told, "lossy: Drop_Every 3 loses frames 3, 6 and 9 of ten, and only those");
      Third.Receive (Frame, Count, 0.0);
      Check (Count = 0, "lossy: the lost frames never arrive");
      Check (Third.Dropped_Frames = 3, "lossy: and are counted");

      for V in Byte range 1 .. 10 loop
         None.Send ([1 => V]);
      end loop;
      loop
         None.Receive (Frame, Count, 0.0);
         exit when Count = 0;
         Passed := Passed + 1;
      end loop;
      Check (Passed = 10 and then None.Dropped_Frames = 0,
             "lossy: Drop_Every 0 loses nothing");

      for V in Byte range 1 .. 10 loop
         Every.Send ([1 => V]);
      end loop;
      Every.Receive (Frame, Count, 0.0);
      Check (Count = 0 and then Every.Dropped_Frames = 10,
             "lossy: Drop_Every 1 loses everything");
   end Lossy_Tests;

   ---------------------------------------------------------------------
   --  Beacon.Bridge over the loopback
   ---------------------------------------------------------------------

   --  Egress alone: the test reads the wire.
   procedure Egress_Test;
   procedure Egress_Test is
      package Topic_A is new Beacon.Topic
        (Message_Type => Sample, Queue_Depth => 32, Max_Subscribers => 1);
      package Bridge_A is new Beacon.Bridge
        (Local => Topic_A, Topic_Id => Our_Topic,
         Serialize => Serialize, Deserialize => Deserialize,
         Egress_Mode => Reliable);

      N : constant := 20;

      Net      : aliased Link.Loopback_Transport;
      Pub      : Topic_A.Publisher;
      Frame    : Byte_Array (1 .. Max_Frame);
      Count    : Natural;
      Topic    : Topic_Id_Type;
      Seq      : Sequence_Type;
      Prev     : Sequence_Type := 0;
      Payload  : Byte_Array (1 .. Max_Payload);
      PL       : Natural;
      Status   : Decode_Status;
      Msg      : Sample;
      Valid    : Boolean;
      Received : Natural := 0;
      Frames_Ok, In_Sequence, Values_Ok : Boolean := True;
   begin
      Put_Line ("Beacon.Bridge egress over loopback");
      Bridge_A.Start_Egress (Net'Access);
      Topic_A.Create_Publisher (Pub);

      for I in 1 .. N loop
         Topic_A.Publish (Pub, (Value => Unsigned_32 (100 + I)));
      end loop;

      for I in 1 .. N loop
         Net.Receive (Frame, Count, Wait_Limit);
         exit when Count = 0;
         Received := Received + 1;
         Decode (Frame (1 .. Count), Topic, Seq, Payload, PL, Status);
         Frames_Ok := Frames_Ok and then Status = Ok and then Topic = Our_Topic;
         if I > 1 then
            In_Sequence := In_Sequence and then Seq = Prev + 1;
         end if;
         Prev := Seq;
         Deserialize (Payload (1 .. PL), Msg, Valid);
         Values_Ok := Values_Ok and then Valid and then Msg.Value = Unsigned_32 (100 + I);
      end loop;

      Check (Received = N, "egress: one frame per Publish");
      Check (Frames_Ok, "egress: every frame decodes Ok with the bridge's Topic_Id");
      Check (In_Sequence, "egress: each sequence number is the previous + 1");
      Check (Values_Ok, "egress: payloads carry the published values, in order");
      Net.Receive (Frame, Count, 0.05);
      Check (Count = 0, "egress: no frames beyond the publications");
      Check (Net.Dropped_Frames = 0, "egress: the loopback dropped nothing");

      Bridge_A.Shutdown;
   end Egress_Test;

   --  Ingress alone: the test plays the remote egress, good frames and bad.
   procedure Ingress_Test;
   procedure Ingress_Test is
      package Topic_B is new Beacon.Topic
        (Message_Type => Sample, Queue_Depth => 32, Max_Subscribers => 1);
      package B_Timed is new Topic_B.Timed;
      package Bridge_B is new Beacon.Bridge
        (Local => Topic_B, Topic_Id => Our_Topic,
         Serialize => Serialize, Deserialize => Deserialize);

      Net       : aliased Link.Loopback_Transport;
      Sub       : aliased Topic_B.Subscriber (Reliable);
      Payload   : Byte_Array (1 .. Max_Payload);
      PL        : Natural;
      Frame     : Byte_Array (1 .. Max_Frame);
      Last      : Natural;
      Msg       : Sample;
      Got       : Boolean;
      Delivered : Natural := 0;
      In_Order  : Boolean := True;
   begin
      Put_Line ("Beacon.Bridge ingress over loopback");
      Topic_B.Create_Subscriber (Sub);
      Bridge_B.Start_Ingress (Net'Access);

      --  The values are the order in which good frames must come out.
      Inject (Net, Our_Topic, 0, 1);
      Inject (Net, Our_Topic, 1, 2);
      --  Rejected: another topic's frame. Its sequence is that topic's.
      Inject (Net, Other_Topic, 2, 99);
      --  Rejected: a payload byte flipped after encoding.
      Serialize ((Value => 99), Payload, PL);
      Encode (Our_Topic, 2, Payload (1 .. PL), Frame, Last);
      Frame (Last) := Frame (Last) xor 16#FF#;
      Net.Send (Frame (1 .. Last));
      --  Rejected: shorter than a header.
      Net.Send (Byte_Array'[16#BE#, 16#AC#, 0, 7, 0]);
      --  Rejected: a sound frame whose payload Deserialize refuses. The
      --  frame did cross the wire, so its sequence number (2) counts and
      --  the next frame (3) is not a gap.
      Encode (Our_Topic, 2, Byte_Array'[1, 2, 3], Frame, Last);
      Net.Send (Frame (1 .. Last));
      Inject (Net, Our_Topic, 3, 3);
      --  Frames 4 and 5 are lost on the way: one gap.
      Inject (Net, Our_Topic, 6, 4);
      --  The last frame: once it is out, every frame before it was handled.
      Inject (Net, Our_Topic, 7, 5);

      for Expected in Unsigned_32 range 1 .. 5 loop
         B_Timed.Receive (Sub, Msg, Wait_Span, Got);
         exit when not Got;
         Delivered := Delivered + 1;
         In_Order := In_Order and then Msg.Value = Expected;
      end loop;

      Check (Delivered = 5, "ingress: the five good frames are published locally");
      Check (In_Order, "ingress: in the order they arrived");
      Check (Bridge_B.Rejected_Frames = 4,
             "ingress: foreign topic, bad checksum, short frame, refused payload: 4 rejected");
      Check (Bridge_B.Sequence_Gaps = 1,
             "ingress: 3 -> 6 is one gap; rejected frames make none");
      Check (Topic_B.Pending (Sub) = 0 and then Topic_B.Dropped (Sub) = 0,
             "ingress: nothing else published, nothing dropped");

      Bridge_B.Stop;
   end Ingress_Test;

   --  Egress to ingress through one loopback, Reliable at both ends.
   procedure Round_Trip_Test;
   procedure Round_Trip_Test is
      package Topic_A is new Beacon.Topic
        (Message_Type => Sample, Queue_Depth => 64, Max_Subscribers => 1);
      package Topic_B is new Beacon.Topic
        (Message_Type => Sample, Queue_Depth => 64, Max_Subscribers => 1);
      package B_Timed is new Topic_B.Timed;
      package Bridge_A is new Beacon.Bridge
        (Local => Topic_A, Topic_Id => Our_Topic,
         Serialize => Serialize, Deserialize => Deserialize,
         Egress_Mode => Reliable);
      package Bridge_B is new Beacon.Bridge
        (Local => Topic_B, Topic_Id => Our_Topic,
         Serialize => Serialize, Deserialize => Deserialize);

      --  At most the loopback Depth and the topic Queue_Depth (64), so no
      --  queue on the path can fill.
      N : constant := 50;

      Net       : aliased Link.Loopback_Transport;
      Pub       : Topic_A.Publisher;
      Sub       : aliased Topic_B.Subscriber (Reliable);
      Msg       : Sample;
      Got       : Boolean;
      Delivered : Natural := 0;
      In_Order  : Boolean := True;
   begin
      Put_Line ("Beacon.Bridge round trip over loopback");
      Topic_B.Create_Subscriber (Sub);
      Bridge_B.Start_Ingress (Net'Access);
      Bridge_A.Start_Egress (Net'Access);
      Topic_A.Create_Publisher (Pub);

      for I in 1 .. N loop
         Topic_A.Publish (Pub, (Value => Unsigned_32 (I)));
      end loop;

      for Expected in Unsigned_32 range 1 .. N loop
         B_Timed.Receive (Sub, Msg, Wait_Span, Got);
         exit when not Got;
         Delivered := Delivered + 1;
         In_Order := In_Order and then Msg.Value = Expected;
      end loop;

      Check (Delivered = N, "round trip: every publication arrives");
      Check (In_Order, "round trip: in publication order");
      Check (Bridge_B.Rejected_Frames = 0 and then Bridge_B.Sequence_Gaps = 0,
             "round trip: no rejected frames, no sequence gaps");
      B_Timed.Receive (Sub, Msg, Milliseconds (50), Got);
      Check (not Got and then Topic_B.Dropped (Sub) = 0,
             "round trip: no duplicates, nothing dropped");
      Check (Net.Dropped_Frames = 0, "round trip: the loopback dropped nothing");

      Bridge_A.Shutdown;
      Bridge_B.Stop;
   end Round_Trip_Test;

   --  Egress to ingress with every tenth frame lost on the way.
   procedure Loss_Test;
   procedure Loss_Test is
      package Topic_J is new Beacon.Topic
        (Message_Type => Sample, Queue_Depth => 64, Max_Subscribers => 1);
      package Topic_K is new Beacon.Topic
        (Message_Type => Sample, Queue_Depth => 64, Max_Subscribers => 1);
      package K_Timed is new Topic_K.Timed;
      package Bridge_J is new Beacon.Bridge
        (Local => Topic_J, Topic_Id => Our_Topic,
         Serialize => Serialize, Deserialize => Deserialize,
         Egress_Mode => Reliable);
      package Bridge_K is new Beacon.Bridge
        (Local => Topic_K, Topic_Id => Our_Topic,
         Serialize => Serialize, Deserialize => Deserialize);

      N : constant := 50;

      Net       : aliased Link.Loopback_Transport;
      Bad_Line  : aliased Beacon.Transport.Lossy.Lossy_Transport
                    (Net'Access, Drop_Every => 10);
      Pub       : Topic_J.Publisher;
      Sub       : aliased Topic_K.Subscriber (Reliable);
      Msg       : Sample;
      Got       : Boolean;
      Delivered : Natural := 0;
      Survivors : Boolean := True;
      Deadline  : Time;
   begin
      Put_Line ("Beacon.Bridge over a lossy transport");
      Topic_K.Create_Subscriber (Sub);
      Bridge_K.Start_Ingress (Net'Access);
      Bridge_J.Start_Egress (Bad_Line'Access);
      Topic_J.Create_Publisher (Pub);
      for I in 1 .. N loop
         Topic_J.Publish (Pub, (Value => Unsigned_32 (I)));
      end loop;

      for Expected in Unsigned_32 range 1 .. N loop
         if Expected mod 10 /= 0 then
            K_Timed.Receive (Sub, Msg, Wait_Span, Got);
            exit when not Got;
            Delivered := Delivered + 1;
            Survivors := Survivors and then Msg.Value = Expected;
         end if;
      end loop;
      --  Message 50 is lost, so nothing arrives to say it was sent.
      Deadline := Clock + Wait_Span;
      while Bad_Line.Dropped_Frames < 5 and then Clock < Deadline loop
         delay 0.001;
      end loop;

      Check (Delivered = 45 and then Survivors,
             "loss: the 45 messages not lost arrive in order");
      Check (Bad_Line.Dropped_Frames = 5, "loss: five of 50 frames were lost");
      Check (Bridge_K.Sequence_Gaps = 4,
             "loss: four show as gaps; the last frame sent was lost, and nothing shows it");
      Check (Bridge_K.Rejected_Frames = 0 and then Bridge_J.Egress_Drops = 0
             and then Bridge_J.Egress_Failures = 0,
             "loss: a lost frame is not a rejected frame, an egress drop or a failure");

      Bridge_J.Shutdown;
      Bridge_K.Stop;
   end Loss_Test;

   --  A Best_Effort egress behind a transport that has stopped sending.
   procedure Egress_Drop_Test;
   procedure Egress_Drop_Test is
      package Topic_L is new Beacon.Topic
        (Message_Type => Sample, Queue_Depth => 4, Max_Subscribers => 1);
      package Bridge_L is new Beacon.Bridge
        (Local => Topic_L, Topic_Id => Our_Topic,
         Serialize => Serialize, Deserialize => Deserialize,
         Egress_Mode => Best_Effort);

      Net      : aliased Gates.Gated_Transport;
      Pub      : Topic_L.Publisher;
      Frame    : Byte_Array (1 .. Max_Frame);
      Count    : Natural;
      Topic    : Topic_Id_Type;
      Seq      : Sequence_Type;
      Next_Seq : Sequence_Type := 0;
      Payload  : Byte_Array (1 .. Max_Payload);
      PL       : Natural;
      Status   : Decode_Status;
      Msg      : Sample;
      Valid    : Boolean;
      Deadline : Time;
      Received : Natural := 0;
      Newest   : Boolean := True;
      No_Gap   : Boolean := True;

      --  Message 1 is in Send. Of 2 .. 11, a queue of 4 keeps the newest.
      Survivors : constant array (1 .. 5) of Unsigned_32 := [1, 8, 9, 10, 11];
   begin
      Put_Line ("Beacon.Bridge egress drops");
      Bridge_L.Start_Egress (Net'Access);
      Topic_L.Create_Publisher (Pub);
      Topic_L.Publish (Pub, (Value => 1));
      Deadline := Clock + Wait_Span;
      while not Net.Door.Is_Waiting and then Clock < Deadline loop
         delay 0.001;
      end loop;
      Check (Bridge_L.Egress_Drops = 0, "egress drops: none while egress keeps up");
      for V in Unsigned_32 range 2 .. 11 loop
         Topic_L.Publish (Pub, (Value => V));
      end loop;
      Check (Bridge_L.Egress_Drops = 6,
             "egress drops: ten messages into a stalled queue of 4: 6 counted");

      Net.Door.Open;
      for V of Survivors loop
         Net.Receive (Frame, Count, Wait_Limit);
         exit when Count = 0;
         Received := Received + 1;
         Decode (Frame (1 .. Count), Topic, Seq, Payload, PL, Status);
         Deserialize (Payload (1 .. PL), Msg, Valid);
         Newest := Newest and then Status = Ok and then Valid
           and then Topic = Our_Topic and then Msg.Value = V;
         No_Gap := No_Gap and then Seq = Next_Seq;
         Next_Seq := Next_Seq + 1;
      end loop;
      Check (Received = 5 and then Newest, "egress drops: the newest four are still sent");
      Check (No_Gap,
             "egress drops: the sequence has no gap, so only Egress_Drops shows the loss");
      Check (Bridge_L.Egress_Failures = 0, "egress drops: a drop is not a failure");

      Bridge_L.Shutdown;
   end Egress_Drop_Test;

   --  Ingress over a transport that fails twice after three frames, then
   --  works again; and a Deserialize that raises.
   procedure Ingress_Fault_Test;
   procedure Ingress_Fault_Test is
      package Topic_C is new Beacon.Topic
        (Message_Type => Sample, Queue_Depth => 32, Max_Subscribers => 1);
      package C_Timed is new Topic_C.Timed;
      package Bridge_C is new Beacon.Bridge
        (Local => Topic_C, Topic_Id => Our_Topic,
         Serialize => Serialize, Deserialize => Deserialize_Or_Raise);

      Net       : aliased Faults.Faulty_Transport;
      Sub       : aliased Topic_C.Subscriber (Reliable);
      Msg       : Sample;
      Got       : Boolean;
      Delivered : Natural := 0;
      In_Order  : Boolean := True;
      Start     : Time;
   begin
      Put_Line ("Beacon.Bridge ingress failures");
      Net.Fail_After := 3;
      Net.Fail_Times := 2;
      for I in 1 .. 5 loop
         Inject (Net.Inner, Our_Topic, Sequence_Type (I - 1), Unsigned_32 (I));
      end loop;
      Inject (Net.Inner, Our_Topic, 5, Poison);
      Inject (Net.Inner, Our_Topic, 6, 6);
      Topic_C.Create_Subscriber (Sub);
      Start := Clock;
      Bridge_C.Start_Ingress (Net'Access);

      for Expected in Unsigned_32 range 1 .. 6 loop
         C_Timed.Receive (Sub, Msg, Wait_Span, Got);
         exit when not Got;
         Delivered := Delivered + 1;
         In_Order := In_Order and then Msg.Value = Expected;
      end loop;

      Check (Net.Raised = 2, "ingress fault: Receive raised Socket_Error twice");
      Check (Delivered = 6 and then In_Order,
             "ingress fault: every good frame, before and after, is published in order");
      Check (Clock - Start >= Milliseconds (180),
             "ingress fault: it waited 100 ms after each, and did not spin");
      Check (Bridge_C.Ingress_Failures = 3,
             "ingress fault: two from Receive and one from Deserialize are counted");
      Check (Bridge_C.Rejected_Frames = 0 and then Bridge_C.Sequence_Gaps = 0
             and then Bridge_C.Ingress_Drops = 0,
             "ingress fault: a failure is not a rejected frame, a gap or a drop");

      Bridge_C.Shutdown;
   end Ingress_Fault_Test;

   --  Egress with a Serialize that raises on message 2 and a transport
   --  that raises on message 4.
   procedure Egress_Fault_Test;
   procedure Egress_Fault_Test is
      package Topic_D is new Beacon.Topic
        (Message_Type => Sample, Queue_Depth => 32, Max_Subscribers => 1);
      package Bridge_D is new Beacon.Bridge
        (Local => Topic_D, Topic_Id => Our_Topic,
         Serialize => Serialize_Or_Raise, Deserialize => Deserialize,
         Egress_Mode => Reliable);

      Net      : aliased Faults.Faulty_Transport;
      Pub      : Topic_D.Publisher;
      Frame    : Byte_Array (1 .. Max_Frame);
      Count    : Natural;
      Topic    : Topic_Id_Type;
      Seq      : Sequence_Type;
      Payload  : Byte_Array (1 .. Max_Payload);
      PL       : Natural;
      Status   : Decode_Status;
      Msg      : Sample;
      Valid    : Boolean;
      Received : Natural := 0;
      As_Sent  : Boolean := True;

      --  What must reach the wire. Message V has sequence V - 1.
      Survivors : constant array (1 .. 4) of Unsigned_32 := [1, 3, 5, 6];
   begin
      Put_Line ("Beacon.Bridge egress failures");
      Net.Fail_Send := 3;   --  message 2 never gets as far as Send
      Bridge_D.Start_Egress (Net'Access);
      Topic_D.Create_Publisher (Pub);
      for V in Unsigned_32 range 1 .. 6 loop
         Topic_D.Publish (Pub, (Value => (if V = 2 then Poison else V)));
      end loop;

      for V of Survivors loop
         Net.Inner.Receive (Frame, Count, Wait_Limit);
         exit when Count = 0;
         Received := Received + 1;
         Decode (Frame (1 .. Count), Topic, Seq, Payload, PL, Status);
         Deserialize (Payload (1 .. PL), Msg, Valid);
         As_Sent := As_Sent and then Status = Ok and then Valid
           and then Topic = Our_Topic
           and then Msg.Value = V and then Seq = Sequence_Type (V - 1);
      end loop;

      Check (Received = 4, "egress fault: the messages that did not fail are all sent");
      Check (As_Sent,
             "egress fault: a failed message uses its sequence number, so it shows as a gap");
      Check (Bridge_D.Egress_Failures = 2,
             "egress fault: one from Serialize and one from Send are counted");

      Bridge_D.Shutdown;
   end Egress_Fault_Test;

   --  A local Reliable subscriber that nobody reads.
   procedure Ingress_Drop_Test;
   procedure Ingress_Drop_Test is
      package Topic_E is new Beacon.Topic
        (Message_Type => Sample, Queue_Depth => 4, Max_Subscribers => 2);
      package Bridge_E is new Beacon.Bridge
        (Local => Topic_E, Topic_Id => Our_Topic,
         Serialize => Serialize, Deserialize => Deserialize);

      Net      : aliased Link.Loopback_Transport;
      Sub      : aliased Topic_E.Subscriber (Reliable);
      Newest   : aliased Topic_E.Subscriber (Best_Effort);
      Msg      : Sample;
      Got      : Boolean;
      Deadline : Time;
   begin
      Put_Line ("Beacon.Bridge ingress drops");
      Topic_E.Create_Subscriber (Sub);
      Topic_E.Create_Subscriber (Newest);
      Bridge_E.Start_Ingress (Net'Access);
      for I in 1 .. 10 loop
         Inject (Net, Our_Topic, Sequence_Type (I - 1), Unsigned_32 (I));
      end loop;
      Deadline := Clock + Wait_Span;
      while Topic_E.Dropped (Newest) < 6 and then Clock < Deadline loop
         delay 0.01;
      end loop;
      --  Stop waits for the last frame to be counted.
      Bridge_E.Stop;

      Check (Bridge_E.Ingress_Drops = 6,
             "drops: ten frames, a Reliable queue of 4 nobody reads: 6 counted");
      Topic_E.Try_Receive (Sub, Msg, Got);
      Check (Got and then Msg.Value = 1, "drops: the Reliable subscriber has the oldest");
      Topic_E.Try_Receive (Newest, Msg, Got);
      Check (Got and then Msg.Value = 7,
             "drops: the Best_Effort subscriber still got every frame, and has the newest");
      Check (Bridge_E.Rejected_Frames = 0 and then Bridge_E.Sequence_Gaps = 0
             and then Bridge_E.Ingress_Failures = 0,
             "drops: a drop is not a rejected frame, a gap or a failure");
   end Ingress_Drop_Test;

   --  After Stop: Reliable egress must not block the publisher, and
   --  nothing may touch the transport.
   procedure Stop_Test;
   procedure Stop_Test is
      package Topic_F is new Beacon.Topic
        (Message_Type => Sample, Queue_Depth => 4, Max_Subscribers => 1);
      package Topic_G is new Beacon.Topic
        (Message_Type => Sample, Queue_Depth => 4, Max_Subscribers => 1);
      package Bridge_F is new Beacon.Bridge
        (Local => Topic_F, Topic_Id => Our_Topic,
         Serialize => Serialize, Deserialize => Deserialize,
         Egress_Mode => Reliable);
      package Bridge_G is new Beacon.Bridge
        (Local => Topic_G, Topic_Id => Our_Topic,
         Serialize => Serialize, Deserialize => Deserialize);

      Out_Net  : aliased Faults.Faulty_Transport;
      In_Net   : aliased Faults.Faulty_Transport;
      Pub      : Topic_F.Publisher;
      Frame    : Byte_Array (1 .. Max_Frame);
      Count    : Natural;
      Receives : Natural;
      Deadline : Time;
   begin
      Put_Line ("Beacon.Bridge Stop and Shutdown");
      Bridge_F.Start_Egress (Out_Net'Access);
      Topic_F.Create_Publisher (Pub);
      Topic_F.Publish (Pub, (Value => 1));
      Out_Net.Inner.Receive (Frame, Count, Wait_Limit);
      Check (Count > 0 and then Out_Net.Sends = 1, "stop: egress forwards before Stop");
      Bridge_F.Stop;

      --  25 times the queue. If nobody drains, this blocks and the
      --  watchdog fails the run.
      for I in 1 .. 100 loop
         Topic_F.Publish (Pub, (Value => Unsigned_32 (I)));
      end loop;
      Check (True, "stop: 100 Publish calls to a stopped Reliable egress do not block");
      Bridge_F.Shutdown;
      Check (Out_Net.Sends = 1, "stop: and none of them is sent");
      Check (Bridge_F.Egress_Failures = 0, "stop: discarding is not a failure");
      Bridge_F.Shutdown;
      Bridge_F.Stop;
      Check (True, "stop: Shutdown and Stop can be called again");

      --  Call Stop while ingress is waiting inside Receive.
      Bridge_G.Start_Ingress (In_Net'Access);
      Deadline := Clock + Wait_Span;
      while not In_Net.Receiving and then Clock < Deadline loop
         delay 0.001;
      end loop;
      Bridge_G.Stop;
      Check (not In_Net.Receiving, "stop: returns only once ingress has left Receive");
      Receives := In_Net.Receives;
      delay 0.25;   --  more than two poll timeouts
      Check (In_Net.Receives = Receives, "stop: ingress never calls Receive again");
      Bridge_G.Shutdown;
   end Stop_Test;

   --  Each Start_* works once.
   procedure Start_Guard_Test;
   procedure Start_Guard_Test is
      --  Room for more subscribers and nothing published, so only the
      --  bridge's own state can refuse the second Start_Egress and the
      --  starts after Stop. Has_Publisher alone would refuse the second
      --  Start_Ingress.
      package Topic_H is new Beacon.Topic
        (Message_Type => Sample, Queue_Depth => 4, Max_Subscribers => 4);
      package Topic_I is new Beacon.Topic
        (Message_Type => Sample, Queue_Depth => 4, Max_Subscribers => 4);
      package Bridge_H is new Beacon.Bridge
        (Local => Topic_H, Topic_Id => Our_Topic,
         Serialize => Serialize, Deserialize => Deserialize);
      package Bridge_I is new Beacon.Bridge
        (Local => Topic_I, Topic_Id => Our_Topic,
         Serialize => Serialize, Deserialize => Deserialize);

      Net : aliased Link.Loopback_Transport;

      generic
         with procedure Start
           (T : not null access Beacon.Transport.Transport'Class);
      function Refused return Boolean;
      function Refused return Boolean is
      begin
         Start (Net'Access);
         return False;
      exception
         when Ada.Assertions.Assertion_Error => return True;
      end Refused;

      function H_Egress_Refused  is new Refused (Bridge_H.Start_Egress);
      function H_Ingress_Refused is new Refused (Bridge_H.Start_Ingress);
      function I_Egress_Refused  is new Refused (Bridge_I.Start_Egress);
      function I_Ingress_Refused is new Refused (Bridge_I.Start_Ingress);
   begin
      Put_Line ("Beacon.Bridge start guards");
      Check (not Bridge_H.Egress_Started and then not Bridge_H.Ingress_Started
             and then not Bridge_H.Is_Stopped, "start: a new bridge is idle");
      Bridge_H.Start_Egress (Net'Access);
      Check (Bridge_H.Egress_Started and then not Bridge_H.Ingress_Started,
             "start: Egress_Started follows Start_Egress");
      Check (H_Egress_Refused, "start: a second Start_Egress is refused");
      Check (Topic_H.Subscriber_Count = 1, "start: and registers nothing");
      Bridge_H.Start_Ingress (Net'Access);
      Check (Bridge_H.Ingress_Started, "start: Ingress_Started follows Start_Ingress");
      Check (H_Ingress_Refused, "start: a second Start_Ingress is refused");
      Bridge_H.Shutdown;

      Bridge_I.Stop;
      Check (Bridge_I.Is_Stopped, "start: Stop with nothing started returns");
      Check (I_Egress_Refused and then I_Ingress_Refused,
             "start: both are refused after Stop");
      Check (Topic_I.Subscriber_Count = 0 and then not Topic_I.Has_Publisher,
             "start: and leave the topic alone");
      Bridge_I.Shutdown;
   end Start_Guard_Test;

begin
   Put_Line ("Beacon.Transport.Loopback, Beacon.Transport.Lossy and Beacon.Bridge tests");
   Watchdog.Arm (60.0);

   Loopback_Tests;
   Bound_Tests;
   Lossy_Tests;
   Egress_Test;
   Ingress_Test;
   Round_Trip_Test;
   Loss_Test;
   Egress_Drop_Test;
   Ingress_Fault_Test;
   Egress_Fault_Test;
   Ingress_Drop_Test;
   Stop_Test;
   Start_Guard_Test;
   Check (True, "every bridge task ended, so every bridge scope could close");

   Watchdog.Disarm;
   New_Line;
   if Failures = 0 then
      Put_Line ("all passed");
   else
      Put_Line (Natural'Image (Failures) & " failure(s)");
      Ada.Command_Line.Set_Exit_Status (Ada.Command_Line.Failure);
   end if;
end Bridge_Tests;
