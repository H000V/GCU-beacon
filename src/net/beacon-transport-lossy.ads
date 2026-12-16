--  Beacon.Transport.Lossy: loses every Nth frame on purpose.
--
--     Net  : aliased Beacon.Transport.UDP.UDP_Transport;
--     Link : aliased Beacon.Transport.Lossy.Lossy_Transport
--              (Inner => Net'Access, Drop_Every => 10);
--     ...
--     Sender_Bridge.Start_Egress (Link'Access);
--
--  Wraps any other transport. Send discards frames N, 2N, 3N and so on,
--  where N is Drop_Every, and passes the rest to Inner. The sender is not
--  told, as with a real loss. Receive is Inner's.
--
--  For showing and testing loss detection: UDP on one machine almost
--  never loses a frame, so a Sequence_Gaps of 0 does not say whether gaps
--  would be noticed. The losses are regular, not random, so the receiver
--  can check its counters against exact numbers.
--
--  Two limits of sequence numbers to expect. Losing the last frame sent
--  makes no gap, because no later frame shows it is missing. Neighbouring
--  losses make one gap together, not one each.

package Beacon.Transport.Lossy is

   --  Drop_Every => 0 loses nothing, and 1 loses everything. Inner must
   --  be open before the first Send or Receive. This package never closes
   --  it.
   type Lossy_Transport
     (Inner      : not null access Transport'Class;
      Drop_Every : Natural)
   is limited new Transport with private;

   --  Safe to call from several tasks if Inner.Send is.
   overriding procedure Send
     (T : in out Lossy_Transport; Frame : Wire.Byte_Array);

   overriding procedure Receive
     (T       : in out Lossy_Transport;
      Frame   : out Wire.Byte_Array;
      Count   : out Natural;
      Timeout : Duration);

   --  Frames Send discarded. Saturates at Natural'Last.
   function Dropped_Frames (T : Lossy_Transport) return Natural;

private

   protected type Drop_Counter is
      --  Counts one frame. Drop is True if it is one to lose.
      procedure Next (Drop_Every : Natural; Drop : out Boolean);
      function Drop_Count return Natural;
   private
      --  Frames passed on since the last one lost.
      Passed : Natural := 0;
      Drops  : Natural := 0;
   end Drop_Counter;

   type Lossy_Transport
     (Inner      : not null access Transport'Class;
      Drop_Every : Natural)
   is limited new Transport with record
      Counter : Drop_Counter;
   end record;

end Beacon.Transport.Lossy;
