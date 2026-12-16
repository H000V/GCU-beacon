--  Beacon.Transport.Loopback: an in-memory transport inside one process.
--
--     package Link is new Beacon.Transport.Loopback (Depth => 64);
--     Net  : aliased Link.Loopback_Transport;
--     ...
--     Sender_Bridge.Start_Egress (Net'Access);
--     Receiver_Bridge.Start_Ingress (Net'Access);
--
--  A bounded FIFO of frames. Send queues a copy of the frame and Receive
--  takes the oldest one, so each frame is received once. It is a queue,
--  not a multicast group: connect one ingress to it.
--
--  A full queue drops the frame being sent and counts it, as a full
--  socket buffer would. Send never blocks, so a stalled receiver cannot
--  stall the sender.
--
--  Written for the bridge tests (Task 4.2b): with no sockets and no
--  multicast routing, every bridge counter can be checked exactly.
--  Desktop only (src/net): Receive is a timed entry call, which the
--  Jorvik profile forbids. The queue holds Depth frames of up to
--  Wire.Max_Frame bytes inside the object, so give a large Depth a
--  library-level object rather than a task stack.

with Beacon.Queue;

generic
   Depth : Positive;
package Beacon.Transport.Loopback is

   type Loopback_Transport is limited new Transport with private;

   --  Queues a copy of Frame, or drops it if Depth frames are already
   --  waiting. Frame'Length must not exceed Wire.Max_Frame.
   overriding procedure Send
     (T : in out Loopback_Transport; Frame : Wire.Byte_Array);

   --  Takes the oldest frame, waiting up to Timeout for one to arrive.
   --  Count = 0 on timeout; a zero or negative Timeout never blocks.
   --  Frame must be long enough for the frame taken; a buffer of
   --  Wire.Max_Frame bytes always is.
   overriding procedure Receive
     (T       : in out Loopback_Transport;
      Frame   : out Wire.Byte_Array;
      Count   : out Natural;
      Timeout : Duration);

   --  Frames Send dropped because the queue was full. Saturates at
   --  Natural'Last.
   function Dropped_Frames (T : Loopback_Transport) return Natural;

private

   subtype Frame_Length is Natural range 0 .. Wire.Max_Frame;

   type Slot is record
      Length : Frame_Length;
      Data   : Wire.Byte_Array (1 .. Wire.Max_Frame);
   end record;

   package Frames is new Beacon.Queue (Slot, Depth);

   protected type Frame_Queue is
      procedure Put (Frame : Wire.Byte_Array);
      entry Take (Frame : out Wire.Byte_Array; Count : out Natural);
      function Drop_Count return Natural;
   private
      Q     : Frames.Queue_Type := Frames.Empty_Queue;
      Drops : Natural := 0;
      --  Mirror of Frames.Is_Empty (Q), read by the Take barrier.
      Empty : Boolean := True;
   end Frame_Queue;

   type Loopback_Transport is limited new Transport with record
      Queue : Frame_Queue;
   end record;

end Beacon.Transport.Loopback;
