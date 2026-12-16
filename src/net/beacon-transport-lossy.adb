package body Beacon.Transport.Lossy is

   protected body Drop_Counter is

      procedure Next (Drop_Every : Natural; Drop : out Boolean) is
      begin
         if Drop_Every = 0 then
            Drop := False;
         elsif Passed = Drop_Every - 1 then
            Drop   := True;
            Passed := 0;
            Drops  := (if Drops = Natural'Last then Drops else Drops + 1);
         else
            Drop   := False;
            Passed := Passed + 1;
         end if;
      end Next;

      function Drop_Count return Natural is (Drops);

   end Drop_Counter;

   overriding procedure Send
     (T : in out Lossy_Transport; Frame : Wire.Byte_Array)
   is
      Drop : Boolean;
   begin
      T.Counter.Next (T.Drop_Every, Drop);
      if not Drop then
         T.Inner.Send (Frame);
      end if;
   end Send;

   overriding procedure Receive
     (T       : in out Lossy_Transport;
      Frame   : out Wire.Byte_Array;
      Count   : out Natural;
      Timeout : Duration) is
   begin
      T.Inner.Receive (Frame, Count, Timeout);
   end Receive;

   function Dropped_Frames (T : Lossy_Transport) return Natural is
     (T.Counter.Drop_Count);

end Beacon.Transport.Lossy;
