--  Beacon.Bridge: connects one Beacon.Topic instantiation to a Transport.
--
--  This is how "the network backend" works without touching
--  Beacon.Topic: a bridge is just another participant on the local
--  topic. Egress subscribes locally and forwards every message as a
--  frame. Ingress receives frames and publishes them locally.
--
--     process A                              process B
--     app Publisher -> Topic -> Egress ~~UDP~~> Ingress -> Topic -> app Subscriber
--
--  Consequences to notice:
--    * Ingress is the local Publisher on the receiving side, so an
--      application in process B cannot also publish on that topic
--      (single writer). That is intended.
--    * Delivery mode across the wire is Egress_Mode, the mode of the
--      egress's local Subscriber. Reliable egress can block the local
--      publisher if the network cannot keep up; UDP itself is still
--      lossy. The final report must be honest about this (compare to DDS
--      RELIABLE).
--
--  Serialize/Deserialize are the only place Message_Type meets bytes.
--  They are supplied per instantiation, expected to be an overlay of a
--  record with a representation clause (design rule 6), not hand-packing.
--
--  Life cycle. One egress and one ingress per instantiation, each a task
--  started at most once:
--
--     Start_Egress / Start_Ingress   before the first local Publish
--     ...
--     Stop                           nothing touches the transport after it
--     Close the transport            safe now
--     ...                            Publish is still allowed, and discarded
--     Shutdown                       after the last Publish; ends egress
--
--  A program that started an egress must call Shutdown, or it never
--  exits: the egress task outlives Stop, and Ada waits for it.
--
--  Failures. An exception from the transport, Serialize or Deserialize
--  costs the message being handled and is counted; the task carries on
--  with the next one. See Egress_Failures and Ingress_Failures.

with Beacon.Topic;
with Beacon.Wire;
with Beacon.Transport;

generic
   with package Local is new Beacon.Topic (<>);
   Topic_Id : Wire.Topic_Id_Type;
   with procedure Serialize
     (Msg    : Local.Message_Type;
      Buffer : out Wire.Byte_Array;
      Last   : out Natural);
   with procedure Deserialize
     (Buffer : Wire.Byte_Array;
      Msg    : out Local.Message_Type;
      Valid  : out Boolean);
   --  Mode of the egress's local Subscriber. Unused by a bridge that only
   --  runs ingress.
   Egress_Mode : Delivery_Mode := Best_Effort;
package Beacon.Bridge is

   --  Check the preconditions below in every build, as Beacon.Topic does,
   --  so the guard on a second start cannot be compiled out.
   pragma Assertion_Policy (Pre => Check);

   --  True once the matching Start_* has returned. Never False again.
   function Egress_Started  return Boolean;
   function Ingress_Started return Boolean;

   --  True once Stop or Shutdown has been called. Never False again: a
   --  bridge cannot be restarted, because the topic's registry is locked
   --  and its Publisher slot is taken for good.
   function Is_Stopped return Boolean;

   --  Forward local publications to T. Registers a local Subscriber in
   --  Egress_Mode before it returns; counts toward Max_Subscribers. Call
   --  it before the first local Publish, like any Create_Subscriber, and
   --  from the same task.
   procedure Start_Egress
     (T : not null access Transport.Transport'Class)
     with Pre => not Egress_Started
                 and then not Is_Stopped
                 and then not Local.Is_Locked
                 and then Local.Subscriber_Count < Local.Max_Subscribers;

   --  Publish frames arriving on T (with matching Topic_Id) locally.
   --  Takes the local Publisher slot before it returns.
   procedure Start_Ingress
     (T : not null access Transport.Transport'Class)
     with Pre => not Ingress_Started
                 and then not Is_Stopped
                 and then not Local.Has_Publisher;

   --  Stops forwarding in both directions. Returns once neither task will
   --  use the transport again, so closing it next is safe. That takes up
   --  to 100 ms, plus any Send or Publish already in progress.
   --
   --  Ingress ends here. Egress stays, and discards what is still queued
   --  and everything published later, so a Reliable egress never blocks
   --  the publisher. Call Shutdown to end it.
   --
   --  Safe to call again, or with nothing started. Do not call Stop or
   --  Shutdown from Serialize, Deserialize or the transport: those run in
   --  the bridge's own tasks, which would wait for themselves.
   procedure Stop;

   --  Stop, then end the egress task and wait for it to finish. Call it
   --  after the last local Publish: with nobody draining, a later Publish
   --  to a Reliable egress blocks for good once its queue is full.
   --  Safe to call again, or with nothing started.
   procedure Shutdown;

   --  The counters below saturate at Natural'Last.

   --  Frames received with a bad status or a foreign Topic_Id, or whose
   --  payload Deserialize refused.
   function Rejected_Frames return Natural;

   --  Ingress frames whose Sequence was not previous + 1, where previous
   --  is the last frame with a good status and this Topic_Id. This is
   --  the "how lossy is UDP really" number for the report.
   function Sequence_Gaps return Natural;

   --  Good frames that at least one local Reliable subscriber missed
   --  because its queue was full. The other subscribers got the message.
   --  A Best_Effort subscriber's losses are in Local.Dropped instead.
   function Ingress_Drops return Natural;

   --  Messages the egress's own queue dropped because egress could not
   --  keep up with the publisher. They were never given a sequence number,
   --  so the receiver sees no gap: this counter is the only sign of them.
   --  Always 0 for a Reliable egress, which blocks the publisher instead.
   --  It can still grow after Stop, while egress discards what is
   --  published.
   function Egress_Drops return Natural;

   --  Messages not sent because Serialize or Send raised an exception.
   --  Each still uses a sequence number, so the receiver sees a gap.
   function Egress_Failures return Natural;

   --  Exceptions raised by Receive or Deserialize. After one from Receive,
   --  ingress waits 100 ms before it tries again, so a transport that is
   --  broken for good raises this by about 10 per second.
   function Ingress_Failures return Natural;

end Beacon.Bridge;
