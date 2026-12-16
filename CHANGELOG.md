# Changelog

All notable changes to beacon are recorded here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and versions
follow [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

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
  egress task draining (Task 4.4).
- `Stop` returns only once neither bridge task will use the transport
  again, so closing it next is safe (Task 4.4).
- Egress blocks on a timed `Receive` instead of polling every 1 ms
  (Task 4.4).
- `net_subscriber` runs for up to 30 s by default (was 3) and ends by
  itself when the readings do. New arguments: the expected count, and the
  loss to expect. `net_publisher` takes the loss to inject (Task 4.5).

### Fixed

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

[Unreleased]: https://github.com/H000V/GCU-beacon/compare/v0.1.0-inproc...HEAD
[0.1.0-inproc]: https://github.com/H000V/GCU-beacon/releases/tag/v0.1.0-inproc
