# Changelog

All notable changes to beacon are recorded here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and versions
follow [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.2.1-udp] - 2026-12-16

Patch release: fixes the network demo of `v0.2.0-udp`. The library is
the same. For what is new since `v0.1.0-inproc`, and for the known
limitations, see `0.2.0-udp` below.

### Fixed

- The network demo could lose readings inside `net_publisher` on Windows
  and report a failed check. Its queue held 32 readings, too few when a
  multicast send stalls. It now holds 128. `v0.2.0-udp` has this problem;
  the library itself is not affected.

## [0.2.0-udp] - 2026-12-16

Second tagged release: typed topics between two processes, over UDP
multicast. It covers everything since `v0.1.0-inproc`. `src/net/` was an
experimental preview there. It is now tested on every push, on Ubuntu
and Windows, including a run of the demo as two separate processes where
every reading must arrive and injected loss must be noticed. The two
processes have only ever run on one machine, so this release says
nothing about loss on a real network.

The in-process core (`src/`) has no code change since `v0.1.0-inproc`.

To see it, build `demo/` and run these in two terminals, either one
first. Every 10th frame is lost on purpose. The subscriber passes only if
it receives the other 900 readings and sees 99 gaps (the 100th loss is the
last frame, so nothing arrives after it to show a gap):

```
./bin/net_subscriber 239.255.0.1 5000 30 1000 10
./bin/net_publisher  239.255.0.1 5000 1000 10
```

### Added

- `Beacon.Transport.Loopback` (Task 4.2b): an in-memory transport for
  use inside one process, mainly in tests. It is a generic, bounded queue
  of frames (`Depth` frames). `Send` never blocks: when the queue is
  full it drops the new frame and counts it in `Dropped_Frames`, as a
  full socket buffer would. `Receive` waits up to its timeout.
- `bridge_tests` (Task 4.2b): egress and ingress run over the loopback
  in one process, with no sockets, so the bridge counters are checked
  exactly. It covers malformed and foreign frames, sequence gaps, a
  Reliable round trip, and a fault-injection transport that raises
  `Socket_Error` on `Receive`. It runs in CI.
- `ARCHITECTURE.md`: a table of the two delivery policies, two
  delivery modes and three publish forms, with the meaning of all
  twelve combinations. It is the spring 2027 specification for
  `Timed_Publish` and all-or-nothing delivery. A new section gives the
  watchdog pattern for a publisher that must not stall, including
  under Jorvik, and explains why the library has no watchdog.
- `wire_tests` covers the whole frame format (Task 4.2): the byte layout,
  six CRC-32 vectors, every `Decode_Status`, every single-bit flip and
  frames at odd offsets. The new `codec_tests` does the same for the
  demo's message codecs.
- `Beacon.Transport.UDP.Receive_Errors` (Task 4.3): "connection reset"
  errors that `Receive` absorbed.
- `Beacon.Bridge` (Task 4.4): `Shutdown` ends the egress task, and
  `Egress_Started`, `Ingress_Started` and `Is_Stopped` report its state.
  Three new counters: `Egress_Failures`, `Ingress_Failures`, and
  `Ingress_Drops` for messages a full local Reliable subscriber missed.
- `Beacon.Bridge.Egress_Drops` (Task 4.5): messages a Best_Effort egress
  dropped from its own queue. They get no sequence number, so the
  receiver sees no gap and nothing showed them before.
- `Beacon.Transport.Lossy` (Task 4.5): wraps any transport and loses
  every Nth frame on purpose, to show and test loss detection.
- The network demo runs in both directions (Task 4.5). `net_subscriber`
  sends `Start` and `Stop` commands on a second topic, on the next port,
  and `net_publisher` waits for `Start`, so either can be started first
  and no reading is published to nobody. Each program checks its own run:
  exit status 0 for a pass, 2 for a failed check.
- `demo/cross_process_test.sh` (Task 4.6): runs the two programs as
  separate processes and checks their exit status, in five cases. Two of
  them must fail: loss nobody announced, and no publisher at all. It
  replaces the `grep` on the demo's output in CI.
- CI has a Windows job for the network code: wire, bridge and codec tests
  and the cross-process test (Task 4.6).

### Changed

- **Breaking:** the egress delivery mode is now the generic formal
  `Egress_Mode` of `Beacon.Bridge` (default `Best_Effort`), and
  `Start_Egress` no longer takes a `Mode` (Task 4.4).
- **Breaking:** a program that calls `Start_Egress` must call `Shutdown`
  after its last `Publish`, or it does not exit. `Stop` alone leaves the
  egress task draining (Task 4.4). Both changes together:

  ```ada
  package B is new Beacon.Bridge
    (T, Topic_Id => 1, Serialize => Put, Deserialize => Get,
     Egress_Mode => Beacon.Reliable);
  B.Start_Egress (Link'Access);   --  no Mode here any more
  ...
  B.Stop;                         --  Link can be closed after this
  B.Shutdown;                     --  after the last Publish
  ```

- `Stop` returns only once neither bridge task will use the transport
  again, so closing it next is safe (Task 4.4).
- Egress blocks on a timed `Receive` instead of polling every 1 ms
  (Task 4.4).
- UDP `Receive` reuses one selector instead of creating one per call,
  and `Send` and `Receive` no longer copy the frame (Task 4.3).
- `net_subscriber` runs for up to 30 s by default (was 3) and ends by
  itself when the readings do. New arguments: the expected count, and the
  loss to expect. `net_publisher` takes the loss to inject (Task 4.5).

### Fixed

- `Beacon.Wire.Header` has alignment 1, so it can be read at any byte on
  targets that require aligned access. The wire format is unchanged
  (Task 4.1).
- `Beacon.Transport.UDP.Open` leaked the socket when it failed
  (Task 4.3).
- A second process on macOS could not open the same group and port:
  "Address already in use" (Task 4.3).
- On Windows, a "connection reset" left by an earlier UDP send could
  raise `Socket_Error` in `Receive` (Task 4.3).
- `Publish` after `Stop` used freed memory, and could block for good on
  a Reliable egress (Task 4.4).
- An exception from the transport, `Serialize` or `Deserialize` ended the
  bridge task silently. It is now counted and the task continues
  (Task 4.4).
- A second `Start_Egress` replaced the first task. Each direction now
  starts once, checked in every build (Task 4.4).
- `Rejected_Frames` and `Sequence_Gaps` saturate instead of raising
  `Constraint_Error` (Task 4.4).
- `net_publisher` sent about 64 readings per second on Windows, not the
  1,000 it claims: a 1 ms `delay` lasts a whole timer tick there. It now
  follows absolute times (Task 4.5).

### Known limitations

- UDP has no retransmission and no acknowledgement. A lost frame is
  counted, never sent again, so `Reliable` ends where the wire begins.
- `Sequence_Gaps` misses a frame lost before the first one received or
  after the last, and a sender that sends nothing. Only a receiver that
  knows how many messages to expect can tell (see `ARCHITECTURE.md`).
- Nothing has run between two machines. On macOS the one-way demo passed
  after Task 4.3, but the two-way demo of this release was not run there.
- The "connection reset" handling in `Beacon.Transport.UDP` has no test.
- A bridge cannot be restarted after `Stop`, and one topic takes one
  writer: a second `net_subscriber` would be a second writer of commands.
- Still open from `v0.1.0-inproc`: `Try_Publish` delivers to the other
  subscribers when a Reliable one is full, registration is not task-safe,
  and Jorvik is checked on the native runtime only. A stuck Reliable
  subscriber also delays the ones registered after it. The delivery
  policies are planned for Spring 2027 (Tasks 6.A to 6.D).

## [0.1.0-inproc] - 2026-11-18

First tagged release: the in-process core, verified. It covers
everything since the GAP seed (commit `c7e44fd`). The in-process
library (`src/`) is what this release claims. The network code
(`src/net/`: wire framing, UDP transport, bridge) ships as an
experimental preview; Phase 4 has not started on it.

### Added

- Timed receive: `Receive (S, Msg, Timeout, Success)` returns after
  `Timeout` if no message arrives. It lives in the child package
  `Beacon.Topic.Timed` (see Changed).
- Ceiling priority on the protected queue. `Beacon.Topic` takes a
  `Ceiling_Priority` generic parameter (default `System.Priority'Last`),
  and `gnat.adc` sets `Ceiling_Locking` and `Priority_Queuing`.
- Registry lockdown (FR-07). The first `Publish` or `Try_Publish` locks
  the subscriber registry for the rest of the program. `Is_Locked`
  reports it, and `Create_Subscriber` after the lock fails its
  precondition.
- `Delete_Subscriber` removes a subscriber before the first `Publish`
  and frees its slot.
- `Beacon.Queue` is proved with GNATprove for every `Depth`: all 71
  checks, through the harness in `prove/prove.gpr`. This covers absence
  of runtime errors and the ring type invariant. FIFO order is tested,
  not proved.
- `jorvik/`: builds and runs an instance of `Beacon.Topic` under
  `pragma Profile (Jorvik)` with `No_Allocators`,
  `No_Implicit_Heap_Allocations` and `No_Secondary_Stack`.
- Test suites, all run in CI:
  - `queue_property_tests`: 1,000,000 random operations at each of 12
    depths, checked against a reference model.
  - `topic_soak_tests`: a 1 kHz soak, then concurrent `Publish` and
    `Try_Publish` floods. Checks `Dropped (Reliable) = 0` and in-order,
    exactly-once Reliable delivery.
  - `topic_timed_tests`: the timed receive.
  - `topic_tests`: a publisher task blocks on a full Reliable subscriber
    and resumes when it drains; registry lockdown and
    `Delete_Subscriber`.
- `inproc_demo` is now a flight telemetry scenario: attitude at 1 kHz,
  a 100 Hz control loop, power at 5 Hz and ground commands at 10 Hz,
  with ten checks and a non-zero exit status on failure.
- `.gitattributes` forces LF line endings, so Windows checkouts build.

### Changed

- **Breaking:** the four-parameter `Receive` moved from `Beacon.Topic`
  to the generic child `Beacon.Topic.Timed`, because its `select` is
  not allowed under Jorvik. Instantiate it next to the topic:

  ```ada
  package T is new Beacon.Topic (Reading, 32);
  package T_Timed is new T.Timed;
  T_Timed.Receive (Sub, Msg, Milliseconds (10), Got);
  ```

- **Breaking:** the preconditions of `Beacon.Topic` are checked in
  every build, even without `-gnata`. Code that registered a subscriber
  after publishing used to run; it now raises
  `Ada.Assertions.Assertion_Error`.
- The entry barriers of the protected queue read Boolean components
  instead of calling functions, as `Pure_Barriers` requires.
- Best_Effort drop counters saturate at `Natural'Last` instead of
  raising `Constraint_Error`.
- `Beacon.Bridge`: the bridge tasks register their subscriber inside
  the accept body, and `Start_Egress` requires `not Is_Locked`. This
  closes a race with the registry lock.
- `LICENSE` is the official Apache-2.0 text, and `NOTICE` was added.

### Known limitations

- `Try_Publish` on a full Reliable subscriber still delivers to the
  others and returns `Delivered = False`. The configurable policy
  (FR-08) is deferred to Spring 2027.
- Jorvik is checked on the native runtime only. Nothing has run on an
  embedded runtime or a board, and `gnatmem` was not available.
  Ravenscar is not supported: the protected queue has two entries.
- Registration is not task-safe. Register every subscriber from one
  task before the first `Publish`. Once the registry is locked, a
  subscriber must outlive every `Publish`.
- Latency is measured in the soak test, not gated. On Windows the
  timer tick (about 16 ms) dominates timing, and the UDP demo needs a
  longer subscriber window there than on Linux.
- `src/net/` is a preview: the UDP bridge has no retransmission, and
  the wire header still reports `Alignment = 4` (Task 4.1).

[Unreleased]: https://github.com/H000V/GCU-beacon/compare/v0.2.1-udp...HEAD
[0.2.1-udp]: https://github.com/H000V/GCU-beacon/releases/tag/v0.2.1-udp
[0.2.0-udp]: https://github.com/H000V/GCU-beacon/releases/tag/v0.2.0-udp
[0.1.0-inproc]: https://github.com/H000V/GCU-beacon/releases/tag/v0.1.0-inproc
