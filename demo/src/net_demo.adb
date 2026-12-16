with Ada.Text_IO; use Ada.Text_IO;

package body Net_Demo is

   Failures : Natural := 0;

   procedure Check (Cond : Boolean; Name : String) is
   begin
      if Cond then
         Put_Line ("  ok    " & Name);
      else
         Put_Line ("  FAIL  " & Name);
         Failures := Failures + 1;
      end if;
   end Check;

   procedure Check (Name : String; Got, Want : Natural) is
   begin
      Check (Got = Want,
             Name & ":" & Got'Image
             & (if Got = Want then "" else ", expected" & Want'Image));
   end Check;

   procedure Verdict (Program : String) is
   begin
      if Failures = 0 then
         Put_Line (Program & ": passed");
      else
         Put_Line (Program & ": FAILED," & Failures'Image & " check(s)");
         Ada.Command_Line.Set_Exit_Status (Check_Failed);
      end if;
   end Verdict;

end Net_Demo;
