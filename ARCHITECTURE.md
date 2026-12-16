# Architecture

## Layers

```
application (demo/, or yours)
     |
Beacon.Topic  (generic)     Publisher, Subscriber (Mode), protected Bounded_Queue, static registry
     |
Beacon.Queue  (generic)     pure bounded ring buffer, no tasking          SPARK proof target
     |
Beacon                      Delivery_Mode                                 Pure, SPARK

--- src/net/, desktop only, never referenced by the three above ---

Beacon.Bridge (generic)     Egress task: local Subscriber -> frames -> Transport
                            Ingress task: Transport -> frames -> local Publisher
     |               |
Beacon.Wire          Beacon.Transport         frame header by rep clause, CRC-32 / Send, Receive interface
                          |
                     Beacon.Transport.UDP     GNAT.Sockets multicast
                     Beacon.Transport.Loopback, .Lossy    for tests and demos
```

Dependencies point down only. `Topic` and `Queue` never see a byte.
`Bridge` is a client of `Topic` like any application; the network is
invisible to the core.

## Why the ring buffer is outside the protected type

`Beacon.Queue` is plain data: no entries, no barriers, no runtime. It
is the proof target because its whole surface is index arithmetic on a
fixed array. `Beacon.Topic` wraps one in a protected type and adds the
barriers. Proving the ring and testing the protected wrapper separately
is much easier than proving a protected type, which gnatprove handles
but with more friction.

`Empty_Queue` is the only well-formed initial value. `Buffer` is left
uninitialized on purpose (`Element_Type` may have no default); only
slots between `Head` and `Tail` are ever read. The buffer's array type
carries `Relaxed_Initialization`, and the type invariant says exactly
that: `Tail = (Head + Fill) mod Depth`, and the `Fill` slots starting at
`Head` are initialized. Index arithmetic goes through `Add`, which wraps
without the intermediate overflow `(Head + Fill) mod Depth` would hit
when `Depth` is near `Positive'Last`.

GNATprove does not analyze a generic, only its instances. `prove/`
instantiates `Beacon.Queue` with a `Depth` whose value is hidden from
the prover, so `gnatprove -P prove/prove.gpr --mode=all` proves the
queue for every `Depth` (71 checks, all proved; run in CI). FIFO order
of the elements is covered by `queue_tests`, not by the proof.

## Delivery modes

`Subscriber (Mode : Delivery_Mode)`. The mode is a discriminant of the
protected queue too, so the `Push` entry barrier is chosen per
subscriber: `Best_Effort` always open, `Reliable` open when not full.

- Reliable: `Publish` blocks on that subscriber until it has room.
  `Try_Publish` reports `Delivered = False` and skips it. `Dropped` is
  always 0.
- Best_Effort: `Push` never blocks; when full the oldest element is
  overwritten and `Drops` counts it.

One writer per topic instantiation. `Create_Publisher` refuses a second.
Fan-out is per subscriber in registration order, one protected call
each; there is no global lock across subscribers, so a blocked Reliable
subscriber holds up publication to the ones after it. Keep Reliable
subscribers first if that matters, or use `Try_Publish`. The two-pass
fan-out planned for spring 2027 (Task 6.A) removes this caveat.

## Policies, delivery modes and publish forms

Three choices fix what happens to a message, one from each row:

| Choice | Set per | Options |
| :--- | :--- | :--- |
| Policy | topic | Partial, All-or-nothing |
| Delivery mode | subscriber | `Reliable`, `Best_Effort` |
| Publish form | call | `Publish`, `Try_Publish`, `Timed_Publish` |

That makes 2 × 2 × 3 = 12 combinations, and each one has a defined
meaning below. There are no other knobs. One topic can mix both
delivery modes, so read the row for each of its subscribers.

Beacon implements Partial with `Publish` and `Try_Publish` today.
`Timed_Publish` (Task 6.C) and All-or-nothing (Task 6.D) are planned
for spring 2027, and this section is their specification. The axes
come from the 11/20/2026 meeting with AdaCore
([notes](docs/STAKEHOLDER_MEETING_2026_11_20.md)).

A subscriber *has room* when its queue can take the message now: a
Reliable queue that is not full, or any Best_Effort queue (a full one
overwrites its oldest message and counts it in `Dropped`). A message is
*skipped* for a subscriber when the publish form gives up on it:
nothing is queued, so a skip is not a drop. `Delivered` is the out
parameter of `Try_Publish` and `Timed_Publish`.

| Policy, mode | `Publish` | `Try_Publish` | `Timed_Publish` |
| :--- | :--- | :--- | :--- |
| Partial, Reliable | 1. Waits for room, always queued | 2. Queued if room, else skipped | 3. Waits for room until the deadline, then skipped |
| Partial, Best_Effort | 4. Queued at once | 5. Queued at once | 6. Queued at once |
| All-or-nothing, Reliable | 7. Waits until every Reliable subscriber has room, then queued to all | 8. Queued to all if every Reliable subscriber has room, else to none | 9. As 7 until the deadline, then queued to none |
| All-or-nothing, Best_Effort | 10. Queued with the others | 11. Queued only if queued to all | 12. Queued only if queued to all by the deadline |

### Partial

Each subscriber is handled on its own. A subscriber that cannot take
the message misses it, and the others still get it. This is the only
policy today.

1. **Partial, Reliable, `Publish`.** Waits until this subscriber has
   room, then queues the message. Never skipped, never dropped. Today
   the waits happen in registration order, so subscribers after a full
   one wait too. With the two-pass fan-out (Task 6.A), the others get
   the message first and `Publish` then waits only on the full ones.
2. **Partial, Reliable, `Try_Publish`.** Never blocks. Queued if this
   subscriber has room. If it is full, it is skipped and `Delivered` is
   False; the other subscribers are not affected. The `Skipped` counter
   (Task 6.B) will record which subscriber missed the message.
3. **Partial, Reliable, `Timed_Publish`** (Task 6.C). Waits for room
   like `Publish`, but only until one absolute deadline shared by the
   whole fan-out. A subscriber still full at the deadline is skipped and
   `Delivered` is False, as in 2. A deadline already past behaves like
   `Try_Publish`.
4. **Partial, Best_Effort, `Publish`.** Never blocks. Always queued; a
   full queue overwrites its oldest message and `Dropped` counts it.
5. **Partial, Best_Effort, `Try_Publish`.** As 4. A Best_Effort
   subscriber never makes `Delivered` False.
6. **Partial, Best_Effort, `Timed_Publish`** (Task 6.C). As 4. The
   deadline never applies to a Best_Effort subscriber.

### All-or-nothing

The topic queues each message to every subscriber or to none (Task
6.D). Best_Effort subscribers always have room, so only Reliable
subscribers can hold a message back. This is for topics whose
subscribers must stay in step, such as the four motors of a drone: no
motor may act on a command the others never got.

7. **All-or-nothing, Reliable, `Publish`.** Waits until every Reliable
   subscriber has room, then queues the message to all subscribers in
   one pass. Every message is still delivered, as in 1, but it is not
   queued anywhere while a Reliable subscriber is still full.
8. **All-or-nothing, Reliable, `Try_Publish`.** Never blocks. If every
   Reliable subscriber has room, the message is queued to all and
   `Delivered` is True. If any is full, it is queued to none and
   `Delivered` is False. Delivery is never partial.
9. **All-or-nothing, Reliable, `Timed_Publish`.** As 7, but only until
   the deadline. If a Reliable subscriber is still full then, the
   message is queued to none and `Delivered` is False.
10. **All-or-nothing, Best_Effort, `Publish`.** Queued in the same pass
    as the others, once every Reliable subscriber has room. A full
    queue overwrites its oldest message, as in 4.
11. **All-or-nothing, Best_Effort, `Try_Publish`.** Queued only when
    the message goes to every subscriber. When it goes to none, nothing
    is queued and nothing is overwritten, so `Dropped` does not change.
12. **All-or-nothing, Best_Effort, `Timed_Publish`.** As 11, with the
    deadline of 9.

### In every cell

- Each subscriber receives messages in the order they were published.
  There is one writer, so no publish form reorders them; Best_Effort
  may lose the oldest, never reorder.
- A Reliable subscriber's `Dropped` is always 0. A skipped message was
  never queued, so it is not a drop. Task 6.B defines how a skip, and a
  message queued to none, show in the `Skipped` counter.
- All-or-nothing needs no lock across the queues. Subscribers only
  remove messages and there is one writer, so a queue that has room
  keeps it until the writer pushes. "Check every Reliable queue, then
  push to all" is therefore safe, as long as the topic's one
  `Publisher` is used from one task.
- `Publish` and `Try_Publish` work under Jorvik with both policies.
  `Timed_Publish` needs a timed entry call, which Jorvik forbids, so it
  lives in `Beacon.Topic.Timed`. On Jorvik, use the periodic
  `Try_Publish` pattern in the next section.

## Stuck subscribers and watchdogs

A Reliable subscriber that stops reading fills its queue, and `Publish`
then blocks. That is the contract, not a fault: the stalled publisher
is the visible sign of a broken reader. Beacon reports a full Reliable
subscriber only to `Try_Publish` (and, from Task 6.C, `Timed_Publish`),
as `Delivered = False`. What to do about it is the application's
decision, so the library has no watchdog:

- A watchdog task inside Beacon could see a stuck publisher but not
  free it. Freeing it means aborting the publisher (Jorvik forbids
  `abort`) or discarding the message, which lets a Reliable subscriber
  lose one and quietly breaks `Dropped = 0`.
- Beacon never removes a dead subscriber. The registry is locked after
  the first publish, and that lock is what lets the fan-out walk the
  table without a lock of its own.

A publisher that must not stall does not call `Publish`. On a full
runtime it calls `Timed_Publish` (Task 6.C) or `Try_Publish`. Under
Jorvik there is no `Timed_Publish`. The pattern is a periodic task
that calls `Try_Publish` once per period and counts consecutive
failures; the period is the timeout:

```ada
task body Attitude_Publisher is
   use Ada.Real_Time;
   Period    : constant Time_Span := Milliseconds (10);
   Limit     : constant := 5;   --  50 ms without full delivery
   Next      : Time := Clock;
   Failures  : Natural := 0;
   Delivered : Boolean;
begin
   loop
      delay until Next;
      Next := Next + Period;
      Attitude.Try_Publish (Pub, Read_Attitude, Delivered);
      if Delivered then
         Failures := 0;
      elsif Failures < Limit then
         Failures := Failures + 1;
         if Failures = Limit then
            Enter_Safe_Mode;   --  the application's policy, not Beacon's
         end if;
      end if;
   end loop;
end Attitude_Publisher;
```

`Pub`, `Read_Attitude` and `Enter_Safe_Mode` belong to the application.
The count stops at `Limit`, so the reaction runs once per outage and
`Failures` cannot overflow. With the `Skipped` counter (Task 6.B), the
reaction can also find which subscriber stopped reading.

## The registry

A fixed array of `Max_Subscribers` access values, filled by
`Create_Subscriber` with `S'Unchecked_Access`. Not protected: register
at startup, before any `Publish`, from one task. The in-process demo
shows the failure when this is ignored (tasks activating before `main`
registers) and the cure (a `Go` entry).

Lockdown (FR-07, Task 3.7): the first `Publish` or `Try_Publish` sets
an atomic `Locked` flag that never clears. `Create_Subscriber` and
`Delete_Subscriber` require `not Is_Locked`, so the table is static
while messages flow. `Delete_Subscriber` shifts the later entries up
one place to keep registration order. The lock detects a late
registration; it does not make registering from another task safe.
`Beacon.Topic` sets `Assertion_Policy (Pre => Check)` inside the
generic, so its preconditions hold in builds without `-gnata`.

## Wire

One frame per datagram. 14-byte header: magic, topic id, sequence,
length, CRC-32 over header (checksum zeroed) plus payload. The header
is an Ada record with a representation clause and
`Scalar_Storage_Order => High_Order_First`, overlaid on the byte
array. Network byte order comes from the declaration, not from code.
`Decode` is total: `Too_Short`, `Bad_Magic`, `Bad_Length` (the frame
must be exactly header + length), `Bad_Checksum`, or `Ok`.

CRC-32 is the IEEE 802.3 one (zlib, PNG). Test vector in `wire_tests`.

## Bridge

Two tasks, each allocated at most once per instantiation and never
freed (desktop only; a heap is fine there). Egress blocks on the timed
`Receive` of `Beacon.Topic.Timed` and sends a frame per message with an
incrementing sequence. Ingress waits on the transport with a 100 ms
timeout, decodes, checks the topic id, counts sequence gaps,
deserializes, and `Try_Publish`es locally so a stuck local subscriber
cannot stall the reader. A message that a Reliable subscriber missed
that way is counted in `Ingress_Drops`.

**Ending takes two steps.** The first `Publish` locks the registry, so
the egress subscriber stays registered until the program ends, and a
Reliable one that nobody reads would block the publisher. The
subscriber is therefore declared in the bridge package, not in the
task, and the egress task keeps draining it after `Stop`:

| Call | Ingress task | Egress task | Transport | `Publish` |
| :--- | :--- | :--- | :--- | :--- |
| `Stop` | ends | discards every message | not used again; safe to close | allowed, never blocks on the egress |
| `Shutdown` | ended by `Stop` | ends | as `Stop` | not allowed: a Reliable egress would block |

`Stop` waits until both tasks have let go of the transport, up to about
100 ms. A program that started an egress must call `Shutdown`, because
Ada does not let a program exit while one of its tasks still runs. A
bridge cannot be restarted.

**Failures cost one message, not the task.** An exception from the
transport or the codec is counted (`Egress_Failures`,
`Ingress_Failures`) and the task goes on. Ingress waits 100 ms after a
failed `Receive`, so a dead socket shows as a counter that climbs by
about 10 per second, not as a busy loop. A message egress failed to send
still uses its sequence number, so the other side sees a gap.

Egress with a Reliable subscriber means a slow network blocks the
application's publisher. Egress with Best_Effort means the bridge drops
before the wire does. Neither makes UDP reliable. Milestone 4 is
writing that down properly.

**A message can be lost in three places**, and each has its own counter:

| Where | Counter | Seen by |
| :--- | :--- | :--- |
| Egress queue, Best_Effort | `Egress_Drops` | sender |
| The wire | `Sequence_Gaps` | receiver |
| Local queue after ingress | `Ingress_Drops` (Reliable), `Local.Dropped` (Best_Effort) | receiver |

Egress numbers a message when it takes it from its queue, so a message
dropped in that queue leaves no gap. `Sequence_Gaps` has two blind spots
of its own: a frame lost before the first one received or after the last
one, and a sender that sends nothing. All of them leave it at 0. Only a
receiver that knows how many messages to expect can tell.

## Transport

`Transport` is a limited interface with `Send` and `Receive (Timeout)`.
UDP multicast is the one network implementation. In UDP, conversion
between `Wire.Byte_Array` and `Stream_Element_Array` is an
`Unchecked_Conversion` on same-sized arrays, in one place. A serial
transport is milestone 5.

`Beacon.Transport.Loopback` is a bounded in-memory frame queue for
one process (Task 4.2b). `bridge_tests` runs egress and ingress over
it, so the bridge counters are exact and need no sockets. A full
loopback drops the new frame and counts it, as a full socket buffer
would; `Send` never blocks.

`Beacon.Transport.Lossy` wraps another transport and loses every Nth
frame sent (Task 4.5). The losses are regular, so a test can compare the
receiver's counters with exact numbers.

**One port per topic.** A multicast socket also receives what its own
process sends to the group. If two topics share a port, each ingress gets
the other topic's frames and counts them in `Rejected_Frames`, which then
says nothing about damage. The network demo uses port N for readings and
N + 1 for commands.

## Codecs

Per message type, supplied to the bridge instantiation. The demo's
`Reading` has a representation clause with `High_Order_First`, so
`Serialize` is `Overlay := Msg` and `Deserialize` is
`Msg := Overlay` guarded by `'Valid_Scalars`. That is the pattern: if
a codec needs shifts and masks, the message type is missing a
representation clause.

## What is deliberately not here

- Dynamic discovery. Topics are generic instantiations; participants
  are configured, not found.
- QoS beyond the policies, delivery modes and publish forms above. No
  DDS deadline QoS (the deadline of `Timed_Publish` bounds one call),
  no history depth per reader, no ownership.
- Retransmission. A reliable transport over UDP is a project in itself;
  do the honest measurement first.
- An embedded network transport. `BEACON_NETWORK=no` gives the core,
  which needs a tasking runtime. Jorvik is the supported light-tasking
  profile: CI builds and runs an instance of `Beacon.Topic` under
  `pragma Profile (Jorvik)` with no allocators and no secondary stack
  (`jorvik/jorvik.gpr`, Task 3.4). The check runs on the native
  runtime; it has not been run on an embedded Jorvik runtime.
- A `Receive` with a timeout in the core. It needs a `select ... or
  delay`, which Jorvik forbids (`No_Select_Statements`), so it lives in
  the child package `Beacon.Topic.Timed`, for full runtimes only.
  `Timed_Publish` (Task 6.C) goes there for the same reason.
- Ravenscar. The protected queue has two entries (`Push` and `Pop`) and
  Ravenscar allows one per protected object.
- ZFP support for `Beacon.Topic`. Use `Beacon.Queue` directly there.
