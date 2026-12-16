--  Tests for Telemetry.Codecs (Task 4.2; Command since Task 4.5): the
--  Reading and Command layouts on the wire, Serialize/Deserialize round
--  trips (also at odd buffer offsets and through a full Beacon.Wire
--  frame), and rejection of byte patterns that fail 'Valid_Scalars.
--
--  The Reading'Alignment check fails until Task 4.1 adds Alignment => 1
--  to Telemetry.Reading. That is deliberate; see wire_tests.adb.

with Ada.Command_Line;
with Ada.Text_IO;      use Ada.Text_IO;
with Beacon.Wire;      use Beacon.Wire;
with Telemetry;        use Telemetry;
with Telemetry.Codecs; use Telemetry.Codecs;

procedure Codec_Tests is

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

   procedure Section (Name : String);
   procedure Section (Name : String) is
   begin
      New_Line;
      Put_Line ("[" & Name & "]");
   end Section;

   Zero : constant Reading := (Sensor => 0, Sequence => 0, Temperature => 0.0);

   Known : constant Reading :=
     (Sensor => 16#2A#, Sequence => 16#0102_0304#, Temperature => -2.5);
   --  -2.5 is 16#C020_0000# in IEEE 754 single precision.
   Known_Bytes : constant Byte_Array (1 .. Reading_Bytes) :=
     [16#2A#, 16#01#, 16#02#, 16#03#, 16#04#, 16#C0#, 16#20#, 16#00#, 16#00#];

   Buf   : Byte_Array (1 .. Reading_Bytes + 8);
   Last  : Natural;
   Msg   : Reading;
   Valid : Boolean;

   procedure Round_Trip (Name : String; R : Reading; First : Positive);
   procedure Round_Trip (Name : String; R : Reading; First : Positive) is
   begin
      Buf := [others => 16#55#];
      Serialize_Reading (R, Buf (First .. First + Reading_Bytes - 1), Last);
      Deserialize_Reading (Buf (First .. Last), Msg, Valid);
      Check (Last = First + Reading_Bytes - 1 and then Valid and then Msg = R,
             Name);
   end Round_Trip;

   --  Deserialize Known_Bytes with bytes From .. From + 3 replaced; it
   --  must be refused and leave Msg at the zero default.
   procedure Reject (Name : String; From : Positive; Bytes : Byte_Array);
   procedure Reject (Name : String; From : Positive; Bytes : Byte_Array) is
      B : Byte_Array := Known_Bytes;
   begin
      B (From .. From + Bytes'Length - 1) := Bytes;
      Deserialize_Reading (B, Msg, Valid);
      Check (not Valid and then Msg = Zero, Name);
   end Reject;

begin
   Put_Line ("Telemetry.Codecs tests");

   ---------------------------------------------------------------------
   Section ("layout");
   ---------------------------------------------------------------------

   Check (Reading'Size = Reading_Bytes * 8, "Reading is Reading_Bytes (9) bytes");
   Check (Reading'Alignment = 1,
          "Reading alignment is 1 (Task 4.1; overlaid at any byte offset)");
   Serialize_Reading (Known, Buf (1 .. Reading_Bytes), Last);
   Check (Buf (1) = Known_Bytes (1), "sensor at byte 0");
   Check (Buf (2 .. 5) = Known_Bytes (2 .. 5), "sequence big-endian at bytes 1..4");
   Check (Buf (6 .. 9) = Known_Bytes (6 .. 9),
          "temperature IEEE 754 big-endian at bytes 5..8");

   ---------------------------------------------------------------------
   Section ("round trips");
   ---------------------------------------------------------------------

   Round_Trip ("known reading", Known, 1);
   Round_Trip ("all zero", Zero, 1);
   Round_Trip ("sensor and sequence at their maximum",
               (Sensor => Sensor_Id'Last, Sequence => Natural'Last,
                Temperature => 1.0E30), 1);
   Round_Trip ("tiny negative temperature (-Float'Model_Small)",
               (Sensor => 1, Sequence => 1, Temperature => -Float'Model_Small), 1);
   Round_Trip ("largest finite temperature",
               (Sensor => 2, Sequence => 2, Temperature => Float'Last), 1);
   Round_Trip ("buffer at index 2", Known, 2);
   Round_Trip ("buffer at index 3", Known, 3);
   Round_Trip ("buffer at index 8", Known, 8);

   declare
      Frame   : Byte_Array (1 .. Max_Frame);
      Payload : Byte_Array (1 .. Max_Payload);
      F_Last  : Natural;
      PL      : Natural;
      Topic   : Topic_Id_Type;
      Seq     : Sequence_Type;
      Status  : Decode_Status;
   begin
      Serialize_Reading (Known, Buf (1 .. Reading_Bytes), Last);
      Encode (Topic => Temperature_Topic_Id, Sequence => 77,
              Payload => Buf (1 .. Last), Frame => Frame, Last => F_Last);
      Decode (Frame (1 .. F_Last), Topic, Seq, Payload, PL, Status);
      Deserialize_Reading (Payload (1 .. PL), Msg, Valid);
      Check (Status = Ok and then Topic = Temperature_Topic_Id and then Seq = 77
             and then Valid and then Msg = Known,
             "Serialize -> Wire.Encode -> Wire.Decode -> Deserialize");
   end;

   ---------------------------------------------------------------------
   Section ("rejection");
   ---------------------------------------------------------------------

   Deserialize_Reading (Known_Bytes (1 .. 8), Msg, Valid);
   Check (not Valid and then Msg = Zero, "8-byte buffer refused");
   Deserialize_Reading (Known_Bytes & [1 => 0], Msg, Valid);
   Check (not Valid and then Msg = Zero, "10-byte buffer refused");
   Deserialize_Reading (Byte_Array'(1 .. 0 => 0), Msg, Valid);
   Check (not Valid and then Msg = Zero, "empty buffer refused");

   Reject ("sequence with the sign bit set (-1) refused",
           2, [16#FF#, 16#FF#, 16#FF#, 16#FF#]);
   Reject ("sequence 16#8000_0000# refused", 2, [16#80#, 16#00#, 16#00#, 16#00#]);
   Reject ("temperature quiet NaN refused", 6, [16#7F#, 16#C0#, 16#00#, 16#00#]);
   Reject ("temperature signalling NaN refused", 6, [16#7F#, 16#80#, 16#00#, 16#01#]);
   Reject ("temperature +Inf refused", 6, [16#7F#, 16#80#, 16#00#, 16#00#]);
   Reject ("temperature -Inf refused", 6, [16#FF#, 16#80#, 16#00#, 16#00#]);

   ---------------------------------------------------------------------
   Section ("Command");
   ---------------------------------------------------------------------

   declare
      Cmd : Command;

      function Refused (Bytes : Byte_Array) return Boolean;
      function Refused (Bytes : Byte_Array) return Boolean is
      begin
         Deserialize_Command (Bytes, Cmd, Valid);
         return not Valid;
      end Refused;

      Round_Trips : Boolean := True;
   begin
      Serialize_Command ((Kind => Stop, Target => 16#2A#), Buf (1 .. 2), Last);
      Check (Last = 2 and then Buf (1 .. 2) = Byte_Array'[2, 16#2A#],
             "kind at byte 0 (Stop is 2), target at byte 1");
      for Kind in Command_Kind loop
         for First in 1 .. 2 loop
            Serialize_Command
              ((Kind => Kind, Target => Sensor_Id'Last), Buf (First .. First + 1), Last);
            Deserialize_Command (Buf (First .. Last), Cmd, Valid);
            Round_Trips := Round_Trips and then Valid
              and then Cmd = (Kind => Kind, Target => Sensor_Id'Last);
         end loop;
      end loop;
      Check (Round_Trips, "every kind round-trips, at an odd and an even offset");
      Check (Refused ([0, 7]), "kind 0 refused, so a zeroed payload is no command");
      Check (Refused ([4, 7]), "kind 4 refused");
      Check (Refused ([16#FF#, 7]), "kind 255 refused");
      Check (Refused ([1 => 1]) and then Refused ([1, 7, 0]),
             "1-byte and 3-byte buffers refused");
   end;

   New_Line;
   if Failures = 0 then
      Put_Line ("all passed");
   else
      Put_Line (Natural'Image (Failures) & " failure(s)");
      Ada.Command_Line.Set_Exit_Status (Ada.Command_Line.Failure);
   end if;
end Codec_Tests;
