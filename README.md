# beacon

Typed publish-subscribe messaging in Ada. Topics are generic
instantiations, so a subscriber to a `Telemetry_Topic` receives
`Telemetry.Reading` values, never bytes. Bounded protected queues,
two explicit delivery modes, and a UDP multicast bridge for
cross-process use on the desktop.

GNAT Academic Program capstone project. Proposal title: *Beacon: Typed
Publish-Subscribe Messaging*.

## What it is

The pattern under ROS2 and DDS, scoped to what can be built and proved
in a year. A publisher writes typed values to a topic; any number of
subscribers read them through their own bounded queue. What makes it
worth doing in Ada:

- **The type is the topic.** `package T is new Beacon.Topic (Reading, 32)`
  and every `Publish`/`Receive` on `T` is checked by the compiler. No
  `void*`, no cast, no header field to trust.
- **Delivery mode is a discriminant, not a flag.** `Subscriber (Reliable)`
  never drops and blocks the publisher when full. `Subscriber
  (Best_Effort)` drops its oldest and counts it. `Dropped` is always 0 on
  a Reliable subscriber; that is the checkable form of the promise.
- **Bounded everywhere.** Queue depth and subscriber count are generic
  parameters. No heap in `src/`. `Beacon.Queue` is SPARK and proved
  (see `prove/`).

## What is in the seed

Everything runs. This is a working v0, not a skeleton:

```
src/beacon.ads               Delivery_Mode                                       SPARK
src/beacon-queue.ads         generic bounded ring, Push/Pop/Push_Dropping_Oldest  SPARK, proof target
src/beacon-topic.ads         generic: Publisher, Subscriber (Mode), protected queue, static registry
src/net/beacon-wire.ads      14-byte frame header by rep clause, CRC-32, Encode/Decode
src/net/beacon-transport.ads Transport interface: Send / Receive
src/net/beacon-transport-udp UDP multicast over GNAT.Sockets
src/net/beacon-transport-lossy   wraps a transport and loses every Nth frame, to test loss detection
src/net/beacon-bridge.ads    generic: Egress task (local sub -> wire), Ingress task (wire -> local pub)
demo/telemetry.ads           message types + topic instantiations = the static registry
demo/telemetry-codecs        Serialize/Deserialize by overlay of a rep-claused record
demo/inproc_demo             satellite: attitude 1 kHz, control loop 100 Hz, power 5 Hz, ground 10 Hz; checks both modes, exits non-zero on failure
demo/net_publisher           waits for Start, then 200 readings over UDP at 1 kHz ...
demo/net_subscriber          ... received, CRC-checked, every loss counted; sends Start and Stop back
tests/                       queue (wrap, drop-oldest), topic (fan-out, overflow), topic_timed (receive with timeout), wire (CRC vector, rejects)
jorvik/                      builds and runs a Beacon.Topic instance under pragma Profile (Jorvik), no heap, no secondary stack
prove/                       GNATprove harness: proves Beacon.Queue for every Depth
```

`BEACON_NETWORK=no` drops `src/net/` for targets without sockets.

Read `ARCHITECTURE.md` before touching anything.

## Milestones

1. **Prove `Beacon.Queue`.** Done (Week 9). `gnatprove --mode=all` on
   `prove/prove.gpr` proves all 71 checks for an arbitrary `Depth`: the
   ring index arithmetic never leaves the array or overflows, `Fill`
   stays in range, and the type invariant (`Tail = (Head + Fill) mod
   Depth`, with exactly the live slots initialized, via
   `Relaxed_Initialization`) holds after every operation. FIFO order of
   the elements is tested, not yet proved.
2. **Blocking semantics under load.** A test where a Reliable subscriber
   is full, the publisher blocks in `Publish`, and unblocks when the
   subscriber drains. Then a sustained load test: N tasks, minutes,
   `Dropped (Reliable) = 0` at the end. Always.
3. **Decide the open questions** (below), then change the code to match.
4. **Make the bridge honest.** Measure loss on a real LAN, not loopback.
   Report sequence gaps. Write the page that says what Reliable means
   when the transport underneath is UDP, and compare to DDS RELIABLE
   (retransmit) and BEST_EFFORT.
5. **A second transport.** Serial (UART) is the natural one: it is what
   a board-to-board link looks like, and it forces a framing decision
   (length prefix vs delimiter) that UDP datagrams hid.

## Open decisions (Week 4)

1. `Try_Publish` on a full Reliable subscriber: partial delivery
   (current: the others get it, `Delivered = False`) or all-or-nothing.
   *Still open in code*: a configurable mode was discussed with the
   stakeholders but is not implemented.
2. Registration is not task-safe and must precede any `Publish`. Keep
   as a documented rule (current), or make the registry a protected
   object. The in-process demo shows what happens when you get this
   wrong: it waits on a `Go` entry before publishing. *Closed (Task
   3.7)*: kept as a rule, now enforced. The first `Publish` or
   `Try_Publish` locks the registry (`Is_Locked`), and
   `Create_Subscriber` after that fails its precondition. The
   preconditions of `Beacon.Topic` are checked in every build, even
   without `-gnata`.
3. ~~`Receive` blocks with no timeout.~~ *Closed (Week 8)*: added
   `Receive (S, Msg, Timeout, Success)`. It uses a timed entry call,
   which the Ravenscar and Jorvik profiles forbid, so since Task 3.4
   it is in the child package `Beacon.Topic.Timed`
   (`package T_Timed is new T.Timed;`). The core `Beacon.Topic`
   compiles under Jorvik.
4. Registry holds `Subscriber'Unchecked_Access`: a subscriber declared
   in a scope that exits leaves a dangling entry. Acceptable with the
   "declare at library level" rule, or redesign. *Closed (Task 3.7)*:
   `Delete_Subscriber` removes a subscriber before the first `Publish`.
   Once the registry is locked a subscriber stays registered, so it
   must outlive every `Publish` (library level, or the scope that owns
   the run).

## Build

Three [Alire](https://alire.ada.dev) crates; demo and tests pin the
library by path.

```
alr build                           # library, with src/net
BEACON_NETWORK=no alr build         # library, in-process only
cd tests && alr build && ./bin/queue_tests && ./bin/queue_property_tests && ./bin/topic_tests && ./bin/topic_timed_tests && ./bin/wire_tests && ./bin/bridge_tests
./bin/topic_soak_tests              # multi-task soak, about 16 s
# Jorvik profile and zero-heap check of the core
alr exec -- gprbuild -P jorvik/jorvik.gpr && ./jorvik/bin/jorvik_check
cd demo  && alr build && ./bin/inproc_demo
# two terminals, either one first (readings on port 5000, commands on 5001):
./bin/net_subscriber 239.255.0.1 5000 30 1000       # up to 30 s, expects 1000 readings
./bin/net_publisher  239.255.0.1 5000 1000
# the same with every 10th frame lost on purpose, and detected:
./bin/net_subscriber 239.255.0.1 5000 30 1000 10
./bin/net_publisher  239.255.0.1 5000 1000 10
# or let a script run both and check them, as CI does (Git Bash on Windows):
bash cross_process_test.sh
# proof (alr with adds gnatprove to alire.toml; `alr install gnatprove` avoids that)
alr with gnatprove && alr exec -- gnatprove -P prove/prove.gpr -XBEACON_NETWORK=no --mode=all
```

If a build in `tests/` or `demo/` stops with `imported project file
"beacon.gpr" not found`, Alire's dependency solver timed out (5 s by
default) and saved the failed result. In that folder, give it more time
and solve again:

```
alr settings --set solver.timeout 120 && alr update && alr build
```

GNATprove skips generic units, so `gnatprove -P beacon.gpr` analyzes
nothing in `Beacon.Queue`. Always prove through `prove/prove.gpr`.

Contracts are checked at runtime in every build (`-gnata`). Warnings
are errors.

## Rules of the road

- Topics are generic instantiations. A byte-buffer payload in the
  public API is a rejected design, whatever the reason.
- Queues are bounded at instantiation. No growth.
- `src/` has no network dependency; `src/net/` has no tasking runtime
  requirement beyond what `src/` needs.
- Wire framing is a record with a representation clause, not shifts
  and masks. Same for message codecs.
- The publisher never touches a subscriber's queue except through the
  protected type.

See `CONTRIBUTING.md` for the fork workflow.

## Contact

Olivier Henley, GAP Coordinator, AdaCore. Weekly meeting, plus the
project Discord.

## License

Apache-2.0. See `LICENSE` for the full text and `NOTICE` for the
copyright notice.
