--  Tests for Beacon.Wire (Task 4.2): representation-clause packing and
--  unpacking, CRC-32 test vectors, single-bit-flip rejection, every
--  Decode_Status, and frames at odd offsets.
--
--  The Header'Alignment check fails until Task 4.1 adds Alignment => 1.
--  That is deliberate: on x86 an unaligned overlay works anyway, so the
--  odd-offset round trips alone cannot catch a missing fix.

with Ada.Command_Line;
with Ada.Text_IO;  use Ada.Text_IO;
with Beacon.Wire;  use Beacon.Wire;

procedure Wire_Tests is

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

   function To_Bytes (S : String) return Byte_Array;
   function To_Bytes (S : String) return Byte_Array is
      R : Byte_Array (1 .. S'Length);
   begin
      for I in S'Range loop
         R (I - S'First + 1) := Character'Pos (S (I));
      end loop;
      return R;
   end To_Bytes;

   --  Big-endian helpers, used only to build and inspect frames by hand.
   --  The library itself never does this (design rule 6).

   function Get_BE32 (A : Byte_Array; At_Index : Positive) return Checksum_Type;
   function Get_BE32 (A : Byte_Array; At_Index : Positive) return Checksum_Type is
      R : Checksum_Type := 0;
   begin
      for I in 0 .. 3 loop
         R := R * 256 + Checksum_Type (A (At_Index + I));
      end loop;
      return R;
   end Get_BE32;

   procedure Put_BE32
     (A : in out Byte_Array; At_Index : Positive; V : Checksum_Type);
   procedure Put_BE32
     (A : in out Byte_Array; At_Index : Positive; V : Checksum_Type)
   is
      X : Checksum_Type := V;
   begin
      for I in reverse 0 .. 3 loop
         A (At_Index + I) := Byte (X mod 256);
         X := X / 256;
      end loop;
   end Put_BE32;

   --  Recompute and store the checksum of a hand-edited frame, so a test
   --  can make exactly one field wrong.
   procedure Reseal (F : in out Byte_Array);
   procedure Reseal (F : in out Byte_Array) is
   begin
      Put_BE32 (F, F'First + 10, 0);
      Put_BE32 (F, F'First + 10, Checksum (F));
   end Reseal;

   function Pattern (N : Natural; Seed : Natural := 0) return Byte_Array;
   function Pattern (N : Natural; Seed : Natural := 0) return Byte_Array is
      R : Byte_Array (1 .. N);
   begin
      for I in R'Range loop
         R (I) := Byte ((I * 31 + Seed * 7 + 5) mod 256);
      end loop;
      return R;
   end Pattern;

   Frame    : Byte_Array (1 .. Max_Frame);
   Last     : Natural;
   Payload  : Byte_Array (1 .. Max_Payload);
   PL       : Natural;
   Topic    : Topic_Id_Type;
   Seq      : Sequence_Type;
   Status   : Decode_Status;

   Sample : constant Byte_Array (1 .. 4) := [16#DE#, 16#AD#, 16#BE#, 16#EF#];

   --  Decode F and check status, fields and payload against expectations.
   procedure Round_Trip
     (Name : String;
      T    : Topic_Id_Type;
      S    : Sequence_Type;
      P    : Byte_Array);
   procedure Round_Trip
     (Name : String;
      T    : Topic_Id_Type;
      S    : Sequence_Type;
      P    : Byte_Array) is
   begin
      Encode (Topic => T, Sequence => S, Payload => P,
              Frame => Frame, Last => Last);
      Decode (Frame (1 .. Last), Topic, Seq, Payload, PL, Status);
      Check (Last = Header_Length + P'Length
             and then Status = Ok
             and then Topic = T and then Seq = S
             and then PL = P'Length
             and then Payload (1 .. PL) = P,
             Name);
   end Round_Trip;

   --  Decode must clear its outputs on every failure.
   function Cleared return Boolean is
     (Topic = 0 and then Seq = 0 and then PL = Payload'First - 1);

begin
   Put_Line ("Beacon.Wire tests");

   ---------------------------------------------------------------------
   Section ("layout and packing");
   ---------------------------------------------------------------------

   Check (Header'Size = Header_Length * 8, "header is exactly 14 bytes");
   Check (Header'Alignment = 1,
          "header alignment is 1 (Task 4.1; overlaid at any byte offset)");
   declare
      Probe : constant Header :=
        (Magic => Magic_Value, Topic => 0, Sequence => 0, Length => 0,
         Checksum => 0);
   begin
      Check (Probe.Magic'Position = 0 and then Probe.Topic'Position = 2
             and then Probe.Sequence'Position = 4
             and then Probe.Length'Position = 8
             and then Probe.Checksum'Position = 10,
             "field offsets 0, 2, 4, 8, 10");
   end;

   Encode (Topic => 16#0102#, Sequence => 16#0304_0506#,
           Payload => Pattern (16#0123#), Frame => Frame, Last => Last);
   Check (Frame (1) = 16#BE# and then Frame (2) = 16#AC#,
          "magic is big-endian at bytes 0..1");
   Check (Frame (3) = 16#01# and then Frame (4) = 16#02#,
          "topic is big-endian at bytes 2..3");
   Check (Frame (5 .. 8) = [16#03#, 16#04#, 16#05#, 16#06#],
          "sequence is big-endian at bytes 4..7");
   Check (Frame (9) = 16#01# and then Frame (10) = 16#23#,
          "length is big-endian at bytes 8..9");
   Check (Frame (15 .. Last) = Pattern (16#0123#),
          "payload starts at byte 14");
   declare
      Stored : constant Checksum_Type := Get_BE32 (Frame, 11);
      Copy   : Byte_Array := Frame (1 .. Last);
   begin
      Put_BE32 (Copy, 11, 0);
      Check (Stored = Checksum (Copy),
             "checksum at bytes 10..13 = CRC of frame with field zeroed");
   end;
   Check (Frame (Last + 1 .. Frame'Last) = [Last + 1 .. Frame'Last => 0],
          "Encode zeroes the unused tail of Frame");

   ---------------------------------------------------------------------
   Section ("CRC-32 (IEEE 802.3) test vectors");
   ---------------------------------------------------------------------

   Check (Checksum (Byte_Array'(1 .. 0 => 0)) = 0, "CRC-32 of empty input");
   Check (Checksum (To_Bytes ("a")) = 16#E8B7_BE43#, "CRC-32 of 'a'");
   Check (Checksum (To_Bytes ("123456789")) = 16#CBF4_3926#,
          "CRC-32 of '123456789'");
   Check (Checksum (To_Bytes ("The quick brown fox jumps over the lazy dog"))
            = 16#414F_A339#,
          "CRC-32 of 'The quick brown fox...'");
   Check (Checksum (Byte_Array'(1 .. 32 => 16#00#)) = 16#190A_55AD#,
          "CRC-32 of 32 x 16#00#");
   Check (Checksum (Byte_Array'(1 .. 32 => 16#FF#)) = 16#FF6C_AB0B#,
          "CRC-32 of 32 x 16#FF#");
   Check (Checksum (To_Bytes ("123456789") (3 .. 9))
            = Checksum (To_Bytes ("3456789")),
          "CRC-32 ignores the slice's index base");

   ---------------------------------------------------------------------
   Section ("round trips");
   ---------------------------------------------------------------------

   Round_Trip ("4-byte payload", 7, 42, Sample);
   Round_Trip ("empty payload", 1, 1, Byte_Array'(1 .. 0 => 0));
   Round_Trip ("1-byte payload", 2, 3, [1 => 16#5A#]);
   Round_Trip ("payload of exactly Max_Payload (1024) bytes",
               3, 4, Pattern (Max_Payload));
   Round_Trip ("topic and sequence at their minimum", 0, 0, Sample);
   Round_Trip ("topic and sequence at their maximum",
               Topic_Id_Type'Last, Sequence_Type'Last, Sample);

   Encode (Topic => 9, Sequence => 9, Payload => Sample,
           Frame => Frame, Last => Last);
   declare
      Before : constant Byte_Array := Frame (1 .. Last);
   begin
      Decode (Frame (1 .. Last), Topic, Seq, Payload, PL, Status);
      Check (Status = Ok and then Frame (1 .. Last) = Before,
             "Decode does not modify Frame");
   end;

   ---------------------------------------------------------------------
   Section ("rejection");
   ---------------------------------------------------------------------

   Encode (Topic => 7, Sequence => 42, Payload => Sample,
           Frame => Frame, Last => Last);

   Decode (Frame (1 .. Header_Length - 1), Topic, Seq, Payload, PL, Status);
   Check (Status = Too_Short and then Cleared, "short frame -> Too_Short");

   Decode (Frame (1 .. 0), Topic, Seq, Payload, PL, Status);
   Check (Status = Too_Short and then Cleared, "empty datagram -> Too_Short");

   Decode (Frame (1 .. Last - 1), Topic, Seq, Payload, PL, Status);
   Check (Status = Bad_Length and then Cleared,
          "declared length past end -> Bad_Length");

   --  Frame (Last + 1) is a zero byte left by Encode.
   Decode (Frame (1 .. Last + 1), Topic, Seq, Payload, PL, Status);
   Check (Status = Bad_Length and then Cleared,
          "one trailing byte past Length -> Bad_Length");
   Decode (Frame (1 .. Max_Frame), Topic, Seq, Payload, PL, Status);
   Check (Status = Bad_Length and then Cleared,
          "datagram padded to Max_Frame -> Bad_Length");

   declare
      F : Byte_Array := Frame (1 .. Last);
   begin
      F (2) := 16#AD#;  --  16#BEAD#
      Reseal (F);
      Decode (F, Topic, Seq, Payload, PL, Status);
      Check (Status = Bad_Magic and then Cleared,
             "wrong magic, valid checksum -> Bad_Magic");
      F (1 .. 2) := [16#00#, 16#00#];
      Reseal (F);
      Decode (F, Topic, Seq, Payload, PL, Status);
      Check (Status = Bad_Magic, "zero magic -> Bad_Magic");
   end;

   --  Length fields outside 0 .. Max_Payload, in a datagram whose size
   --  agrees with them, so only the range check can reject them.
   declare
      F      : Byte_Array (1 .. Header_Length + Max_Payload + 1) := [others => 0];
      F_Last : Natural;
   begin
      Encode (Topic => 7, Sequence => 42, Payload => Pattern (Max_Payload),
              Frame => F, Last => F_Last);
      Check (F_Last = F'Last - 1, "1024-byte frame fills all but one byte");
      F (9 .. 10) := [16#04#, 16#01#];  --  Length = 1025
      Reseal (F);
      Decode (F, Topic, Seq, Payload, PL, Status);
      Check (Status = Bad_Length and then Cleared,
             "Length field 1025 (> Max_Payload) -> Bad_Length");
      F (9 .. 10) := [16#FF#, 16#FF#];  --  Length = 65535
      Reseal (F);
      Decode (F, Topic, Seq, Payload, PL, Status);
      Check (Status = Bad_Length and then Cleared,
             "Length field 65535 -> Bad_Length");
   end;

   Frame (Header_Length + 1) := Frame (Header_Length + 1) xor 16#FF#;
   Decode (Frame (1 .. Last), Topic, Seq, Payload, PL, Status);
   Check (Status = Bad_Checksum and then Cleared,
          "flipped payload byte -> Bad_Checksum");

   Encode (Topic => 7, Sequence => 42, Payload => Sample,
           Frame => Frame, Last => Last);
   declare
      F : Byte_Array := Frame (1 .. Last);
   begin
      F (11 .. 14) := [16#00#, 16#00#, 16#00#, 16#00#];
      Decode (F, Topic, Seq, Payload, PL, Status);
      Check (Status = Bad_Checksum, "zeroed checksum field -> Bad_Checksum");
   end;

   ---------------------------------------------------------------------
   Section ("every single-bit flip is rejected");
   ---------------------------------------------------------------------

   --  Expected status by byte: magic -> Bad_Magic, length -> Bad_Length,
   --  everything else (topic, sequence, checksum, payload) -> Bad_Checksum.
   declare
      procedure Flip_All (Name : String; P : Byte_Array);
      procedure Flip_All (Name : String; P : Byte_Array) is
         Flips, Wrong : Natural := 0;
      begin
         Encode (Topic => 513, Sequence => 16#DEAD_BEEF#, Payload => P,
                 Frame => Frame, Last => Last);
         declare
            Good : constant Byte_Array := Frame (1 .. Last);
            F    : Byte_Array := Good;
            Want : Decode_Status;
         begin
            for I in F'Range loop
               Want := (case I - 1 is
                          when 0 .. 1 => Bad_Magic,
                          when 8 .. 9 => Bad_Length,
                          when others => Bad_Checksum);
               for Bit in 0 .. 7 loop
                  F (I) := Good (I) xor Byte (2 ** Bit);
                  Decode (F, Topic, Seq, Payload, PL, Status);
                  Flips := Flips + 1;
                  if Status /= Want or else not Cleared then
                     Wrong := Wrong + 1;
                     if Wrong <= 5 then
                        Put_Line ("        byte" & I'Image & " bit" & Bit'Image
                                  & " -> " & Status'Image);
                     end if;
                  end if;
                  F (I) := Good (I);
               end loop;
            end loop;
         end;
         Check (Wrong = 0,
                Name & ":" & Flips'Image & " flips, each rejected as expected");
      end Flip_All;
   begin
      Flip_All ("4-byte payload", Sample);
      Flip_All ("1024-byte payload", Pattern (Max_Payload, Seed => 3));
   end;

   ---------------------------------------------------------------------
   Section ("frames at odd offsets (guards Task 4.1)");
   ---------------------------------------------------------------------

   for Offset in 2 .. 3 loop
      declare
         Buf : Byte_Array (1 .. Max_Frame + 3) := [others => 16#55#];
         Out_P : Byte_Array (Offset + 10 .. Offset + 9 + Max_Payload);
         F_First : constant Positive := Offset;
      begin
         Encode (Topic => 300, Sequence => 70_000,
                 Payload => Pattern (37, Seed => Offset),
                 Frame => Buf (F_First .. F_First + Max_Frame - 1),
                 Last => Last);
         Check (Last = F_First + Header_Length + 37 - 1
                and then Buf (F_First) = 16#BE#
                and then Buf (F_First + 1) = 16#AC#
                and then Buf (1 .. F_First - 1) = [1 .. F_First - 1 => 16#55#],
                "encode at index" & Offset'Image & ": header in place, prefix untouched");
         Decode (Buf (F_First .. Last), Topic, Seq, Out_P, PL, Status);
         Check (Status = Ok and then Topic = 300 and then Seq = 70_000
                and then PL = Out_P'First + 36
                and then Out_P (Out_P'First .. PL) = Pattern (37, Seed => Offset),
                "decode at index" & Offset'Image
                & " into a payload buffer starting at" & Out_P'First'Image);
         --  Same bytes, copied to an aligned buffer, must decode the same.
         declare
            Aligned : constant Byte_Array (1 .. Last - F_First + 1) :=
              Buf (F_First .. Last);
         begin
            Decode (Aligned, Topic, Seq, Payload, PL, Status);
            Check (Status = Ok and then Topic = 300 and then Seq = 70_000
                   and then Payload (1 .. PL) = Pattern (37, Seed => Offset),
                   "frame encoded at index" & Offset'Image
                   & " decodes from an aligned copy");
         end;
      end;
   end loop;

   New_Line;
   if Failures = 0 then
      Put_Line ("all passed");
   else
      Put_Line (Natural'Image (Failures) & " failure(s)");
      Ada.Command_Line.Set_Exit_Status (Ada.Command_Line.Failure);
   end if;
end Wire_Tests;
