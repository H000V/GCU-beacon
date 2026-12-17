# Project Beacon: Work Breakdown Structure & Schedule
## Fall 2026 Sprint Task Catalog (Weeks 1–15: Sep 07 – Dec 20, 2026)

**Project:** Beacon: Typed Publish-Subscribe Messaging Library in Ada  
**Course:** STG-455: Capstone Project I — Grand Canyon University  
**Sponsor:** AdaCore (GNAT Academic Program - GAP)  
**Engineering Team:**  
* **Hovan Hodges:** Core Systems Engineer  
* **Ryan Tomasko:** Security & Validation Engineer  
* **Praise Jibunor:** Network Systems Engineer  
**Repository:** [`GCU-beacon`](..)  

---

### Phase 1: Environment Setup & Design Decisions (Weeks 1–6: Sep 07 – Oct 18, 2026)

* **Task 1.1: Toolchain Setup & Build Verification**
  * **Lead Engineer:** Hovan Hodges (Core Systems Engineer) with Full Team
  * **Resources Required:** Alire 2.1+ package manager; native GNAT 2022 compiler toolchain (`gnat_native 14+`); GitHub repository ([`GCU-beacon`](..)).
  * **Time Needed:** 6 hours (2 hrs/member across 3 team members) | **Duration:** 1 week (Sep 28 – Oct 04, 2026).
  * **Costs Associated:** \$0.
  * **Predecessors & Successors:**
    * *Predecessors:* None (Project Initiation).
    * *Successors:* Task 1.2, Task 1.3.

* **Task 1.2: Audit Seed Repository**
  * **Lead Engineer:** Hovan Hodges (Core Systems Engineer)
  * **Resources Required:** Native GNAT 2022 compiler toolchain (`gnat_native 14+`); GitHub repository ([`GCU-beacon`](..)); Visual Studio Code.
  * **Time Needed:** 20 hours | **Duration:** 2 weeks (Sep 28 – Oct 11, 2026).
  * **Costs Associated:** \$0.
  * **Predecessors & Successors:**
    * *Predecessors:* Task 1.1.
    * *Successors:* Task 1.3.

* **Task 1.3: Resolve Open Design Decisions**
  * **Lead Engineer:** Full Team (Hovan Hodges, Ryan Tomasko, Praise Jibunor)
  * **Resources Required:** Ada 2022 Reference Manual; OMG DDS v1.4 Specification; [`ARCHITECTURE.md`](../ARCHITECTURE.md).
  * **Time Needed:** 12 hours (4 hrs/member across 3 team members) | **Duration:** 2 weeks (Oct 05 – Oct 18, 2026).
  * **Costs Associated:** \$0.
  * **Predecessors & Successors:**
    * *Predecessors:* Task 1.1, Task 1.2.
    * *Successors:* Task 2.1, Task 2.2, Milestone 1.

---

### Phase 2: Timed Receive & Design Review Presentation (Weeks 7–8: Oct 19 – Nov 01, 2026)

* **Task 2.1: Implement Timed Receive in Topic Body**
  * **Lead Engineer:** Hovan Hodges (Core Systems Engineer)
  * **Resources Required:** GNAT 2022 compiler; Ada tasking runtime; [`src/beacon-topic.ads`](../src/beacon-topic.ads) and [`src/beacon-topic.adb`](../src/beacon-topic.adb); Visual Studio Code.
  * **Time Needed:** 12 hours | **Duration:** 1 week (Oct 19 – Oct 25, 2026).
  * **Costs Associated:** \$0.
  * **Predecessors & Successors:**
    * *Predecessors:* Task 1.3.
    * *Successors:* Task 2.2, Task 2.3.

* **Task 2.2: Timed Receive Unit Tests & Timeout Checks**
  * **Lead Engineer:** Praise Jibunor (Network Systems Engineer)
  * **Resources Required:** Unit test framework; [`tests/src/topic_tests.adb`](../tests/src/topic_tests.adb); Visual Studio Code.
  * **Time Needed:** 12 hours | **Duration:** 1 week (Oct 19 – Oct 25, 2026).
  * **Costs Associated:** \$0.
  * **Predecessors & Successors:**
    * *Predecessors:* Task 1.3, Task 2.1.
    * *Successors:* Task 2.3.

* **Milestone 1: Design Review Presentation 1**
  * **Lead Engineer:** Full Team
  * **Resources Required:** Microsoft PowerPoint; Presentation Slides ([`docs/PRESENTATION_SLIDES.md`](PRESENTATION_SLIDES.md)).
  * **Time Needed:** 8 hours | **Duration:** 4 days (Oct 19 – Oct 22, 2026).
  * **Costs Associated:** \$0.
  * **Predecessors & Successors:**
    * *Predecessors:* Task 1.3.
    * *Successors:* Task 2.3.
  * **Schedule note (11/06/2026):** the presentation on Oct 22 covered the design from Task 1.3. Tasks 2.1 and 2.2 finished on Oct 25, after it, so they are no longer listed as its predecessors.

* **Task 2.3: Harden Protected Queue Entry Barriers**
  * **Lead Engineer:** Hovan Hodges (Core Systems Engineer)
  * **Resources Required:** GNAT tasking runtime with Ceiling Priority Protocol; GDB debugger; [`src/beacon-topic.adb`](../src/beacon-topic.adb); Visual Studio Code.
  * **Time Needed:** 10 hours | **Duration:** 1 week (Oct 26 – Nov 01, 2026).
  * **Costs Associated:** \$0.
  * **Predecessors & Successors:**
    * *Predecessors:* Task 2.1, Milestone 1.
    * *Successors:* Task 2.4, Task 3.1.

* **Task 2.4: Implement Multi-Task Blocking-Publish Test**
  * **Lead Engineer:** Praise Jibunor (Network Systems Engineer)
  * **Resources Required:** Multi-threaded test runner; [`tests/src/topic_tests.adb`](../tests/src/topic_tests.adb); atomic synchronization primitives; Visual Studio Code.
  * **Time Needed:** 16 hours | **Duration:** 1 week (Oct 26 – Nov 01, 2026).
  * **Costs Associated:** \$0.
  * **Predecessors & Successors:**
    * *Predecessors:* Task 2.3.
    * *Successors:* Task 3.1.
  * **⚠ Code Review Changes Required (11/06/2026):**
    * Replace the open TODO at [`tests/src/topic_tests.adb`](../tests/src/topic_tests.adb) line 102: a publisher task calls `Publish` on a full `Reliable` subscriber, the test confirms it is blocked, drains one message, then confirms it resumes and `Dropped (Rel) = 0`.
    * This is currently the only check of the Task 2.3 Ceiling Priority Protocol work under real contention. All existing topic tests run in a single task.

---

### Phase 3: In-Process Soak & Demo Release (Weeks 9–11: Nov 02 – Nov 22, 2026)

* **Task 3.1: Verify Best-Effort Drop-Oldest**
  * **Lead Engineer:** Hovan Hodges (Core Systems Engineer)
  * **Resources Required:** GNAT tracing utilities; GNATprove; [`src/beacon-queue.adb`](../src/beacon-queue.adb); Visual Studio Code.
  * **Status:** Complete (11/04/2026). `Beacon.Queue` proved for every `Depth` (71/71 checks) on 11/06/2026. See [`TASK_3_1_VERIFICATION_REPORT.md`](TASK_3_1_VERIFICATION_REPORT.md).
  * **Time Needed:** 12 hours | **Duration:** 1 week (Nov 02 – Nov 08, 2026).
  * **Costs Associated:** \$0.
  * **Predecessors & Successors:**
    * *Predecessors:* Task 2.3, Task 2.4.
    * *Successors:* Task 3.2.

* **Task 3.2: Drop-Oldest Invariant & Property Tests**
  * **Lead Engineer:** Ryan Tomasko (Security & Validation Engineer)
  * **Resources Required:** Randomized model-based test generator (hand-rolled, `Ada.Numerics.Discrete_Random`); [`tests/src/`](../tests/src); Visual Studio Code.
  * **Status:** Complete (11/07/2026). See [`TASK_3_2_VERIFICATION_REPORT.md`](TASK_3_2_VERIFICATION_REPORT.md).
  * **Time Needed:** 16 hours | **Duration:** 1 week (Nov 02 – Nov 08, 2026).
  * **Costs Associated:** \$0.
  * **Predecessors & Successors:**
    * *Predecessors:* Task 3.1.
    * *Successors:* Task 3.3.

* **Task 3.3: Multi-Task Sustained Soak Stress Test**
  * **Lead Engineer:** Ryan Tomasko (Security & Validation Engineer)
  * **Resources Required:** High-load multi-threaded test environment; CPU utilization monitor (`Ada.Execution_Time` per task, plus an in-test monitor task); [`tests/src/topic_soak_tests.adb`](../tests/src/topic_soak_tests.adb); Visual Studio Code.
  * **Status:** Complete (11/15/2026). See [`TASK_3_3_VERIFICATION_REPORT.md`](TASK_3_3_VERIFICATION_REPORT.md).
  * **Time Needed:** 20 hours | **Duration:** 1 week (Nov 09 – Nov 15, 2026).
  * **Costs Associated:** \$0.
  * **Predecessors & Successors:**
    * *Predecessors:* Task 3.2.
    * *Successors:* Task 3.4, Task 3.5.

* **Task 3.4: Zero-Heap & Embedded Jorvik Audit**
  * **Lead Engineer:** Hovan Hodges (Core Systems Engineer)
  * **Resources Required:** GNAT Jorvik embedded runtime; `gnatmem` heap profiling utility; `-fstack-check` compiler diagnostics; [`beacon.gpr`](../beacon.gpr); Visual Studio Code.
  * **Status:** Code complete (11/12/2026). No embedded runtime run and no `gnatmem`. See [`TASK_3_4_VERIFICATION_REPORT.md`](TASK_3_4_VERIFICATION_REPORT.md).
  * **Time Needed:** 24 hours (re-baselined from 16 on 11/06/2026) | **Duration:** 1 week (Nov 09 – Nov 15, 2026).
  * **Costs Associated:** \$0.
  * **Predecessors & Successors:**
    * *Predecessors:* Task 3.3.
    * *Successors:* Task 3.5, Task 3.7.
  * **⚠ Code Review Changes Required (11/06/2026):** This task now needs code changes, not just an audit. A trial compile of `Beacon.Topic` under `pragma Profile (Jorvik)` fails today:
    * **`Pure_Barriers`** at [`src/beacon-topic.adb`](../src/beacon-topic.adb) lines 12 and 43. Both entry barriers call `Ring.Is_Full` / `Ring.Is_Empty`.
      * *Fix:* keep `Full` and `Empty` Boolean components in `Bounded_Queue`, update them in every operation, and make the barriers read only those components and the `Mode` discriminant.
    * **`No_Select_Statements`** at [`src/beacon-topic.adb`](../src/beacon-topic.adb) line 137. The timed `Receive` added in Task 2.1 uses `select ... or delay`.
      * *Fix (decided 11/06/2026):* move the timed `Receive` into a full-tasking child package, `Beacon.Topic.Timed`, so the core `Beacon.Topic` compiles under Jorvik and desktop builds keep the feature. Move the Task 2.2 timeout tests to the child package and keep them passing. Update the callers (tests, demos, and the Task 4.4 egress).
    * **Ravenscar is out of reach as designed:** `Bounded_Queue` has two entries (`Max_Protected_Entries = 1`). Record Jorvik as the supported light-tasking profile.
    * **Regression check (added 11/15/2026, from Task 3.3):** [`tests/src/topic_soak_tests.adb`](../tests/src/topic_soak_tests.adb) was run against the barrier rewrite and the `Beacon.Topic.Timed` move (commit `c0e0ad7`) and passed, along with every unit suite. The soak caught all 4 seeded `Beacon.Topic` bugs (see [`TASK_3_3_VERIFICATION_REPORT.md`](TASK_3_3_VERIFICATION_REPORT.md) §5) and runs in CI, so it guards later edits too.
    * **Regression guard:** add a CI step that compiles the core units (`src/` with `BEACON_NETWORK=no`, excluding `Beacon.Topic.Timed`) using a configuration file containing `pragma Profile (Jorvik);`. A plain compile on the native toolchain is enough, so the check does not need the embedded runtime.
    * When the fix lands, update the "Runtime needs" comment in [`src/beacon-topic.ads`](../src/beacon-topic.ads) and the light-tasking note in [`ARCHITECTURE.md`](../ARCHITECTURE.md).
    * The `gnatmem` and zero-heap scope stays as planned. The estimate was raised from 16 to 24 hours on 11/06/2026 to cover these code changes.

* **Task 3.5: Expand Flight Telemetry Demo**
  * **Lead Engineer:** Praise Jibunor (Network Systems Engineer)
  * **Resources Required:** Flight simulation models; [`demo/src/inproc_demo.adb`](../demo/src/inproc_demo.adb) and [`demo/src/telemetry.ads`](../demo/src/telemetry.ads); Visual Studio Code.
  * **Status:** Complete (11/16/2026). [`inproc_demo`](../demo/src/inproc_demo.adb) runs attitude (1 kHz), wheel (100 Hz), ground (10 Hz) and power (5 Hz) topics with ten checks, in CI.
  * **Time Needed:** 20 hours | **Duration:** 1 week (Nov 16 – Nov 22, 2026).
  * **Costs Associated:** \$0.
  * **Predecessors & Successors:**
    * *Predecessors:* Task 3.3, Task 3.4.
    * *Successors:* Task 3.6, Milestone 2.

* **Task 3.6: Tag In-Process Release v0.1.0-inproc**
  * **Lead Engineer:** Full Team (Lead: Hovan Hodges)
  * **Resources Required:** Git version control.
  * **Status:** Complete (11/18/2026). Tag `v0.1.0-inproc` and a GitHub pre-release; release notes in [`CHANGELOG.md`](../CHANGELOG.md).
  * **Time Needed:** 14 hours | **Duration:** 1 week (Nov 16 – Nov 22, 2026).
  * **Costs Associated:** \$0.
  * **Predecessors & Successors:**
    * *Predecessors:* Task 3.5, Task 3.7.
    * *Successors:* Task 4.1, Milestone 2.

* **Task 3.7: Subscriber Lifecycle & Registry Lockdown**
  * **Lead Engineer:** Hovan Hodges (Core Systems Engineer)
  * **Resources Required:** GNAT 2022 compiler; [`src/beacon-topic.ads`](../src/beacon-topic.ads) and [`src/beacon-topic.adb`](../src/beacon-topic.adb); [`tests/src/topic_tests.adb`](../tests/src/topic_tests.adb); Visual Studio Code.
  * **Status:** Complete (11/16/2026). `Is_Locked`, `Delete_Subscriber` and the registry lock are in [`src/beacon-topic.ads`](../src/beacon-topic.ads).
  * **Time Needed:** 12 hours | **Duration:** 1 week (Nov 16 – Nov 22, 2026).
  * **Costs Associated:** \$0.
  * **Predecessors & Successors:**
    * *Predecessors:* Task 3.4.
    * *Successors:* Task 3.6, Task 4.4, Task 4.5.
  * **Added 11/06/2026 from the code review** (items U-1 and U-2 in [`UNSCHEDULED_CHANGES_REPORT.md`](UNSCHEDULED_CHANGES_REPORT.md)):
    * **Registry lockdown (FR-07, Open Decision #2):** add a package-level `Locked` flag, set by the first `Publish` or `Try_Publish`, an `Is_Locked` query, and `Pre => not Is_Locked` on `Create_Subscriber`. This keeps design rule 4 (static configuration) and makes the "register before any `Publish`" rule checkable.
    * **Unregister (Open Decision #4):** add `Delete_Subscriber (S : in out Subscriber)` with `Pre => Is_Registered (S) and then not Is_Locked`. It removes `S` from the registry and closes the gap. It works only before the first `Publish`: the lock never clears, so once it is set, subscribers live until the program ends. (Changed 11/16/2026 from "startup and shutdown only", which the permanent lock rules out. Shutdown cleanup for the bridge is the library-level egress subscriber in Task 4.4.)
    * Tests in `topic_tests`: `Create_Subscriber` after the first `Publish` fails its precondition, and a subscriber can be deleted and its slot reused before the lock.
    * Starts after Task 3.4 because both change `src/beacon-topic.adb`. Ships in `v0.1.0-inproc` (Task 3.6).

* **Milestone 2: In-Process Backend Demo**
  * **Lead Engineer:** Full Team
  * **Resources Required:** Visual Studio Code; Google Meet.
  * **Time Needed:** 4 hours | **Duration:** 1 week (Nov 16 – Nov 22, 2026).
  * **Costs Associated:** \$0.
  * **Predecessors & Successors:**
    * *Predecessors:* Task 3.5, Task 3.6.
    * *Successors:* Task 4.1.

---

### Phase 4: Wire Protocol & UDP Prototype (Weeks 13–15: Nov 30 – Dec 20, 2026)

**Schedule change (11/30/2026):** Week 12 (Nov 23 – Nov 29) was the Thanksgiving break, so every Phase 4 task and Milestone 3 moved one week later. Tasks 5.1 and 5.2 moved to Spring 2027 and will be scheduled in the end-of-fall re-plan. Design Review 2 stays on Dec 18.

**Schedule change (12/08/2026):** Task 4.5 moved one week earlier, from Week 15 (Dec 14 – Dec 20) to Week 14 (Dec 07 – Dec 13), so it runs alongside Tasks 4.3 and 4.4. Its predecessor changed from Task 4.4 to Task 3.7, and Task 4.6 now follows both Task 4.4 and Task 4.5. Milestone 4 now also follows Task 4.5, so Design Review 2 can show the finished two-process demo. Milestone 3 stays on Dec 20.

* **Task 4.1: Wire Header Representation Clauses Layout**
  * **Lead Engineer:** Praise Jibunor (Network Systems Engineer)
  * **Resources Required:** System package endianness constants; IEEE 802.3 CRC-32 specification; [`src/net/beacon-wire.ads`](../src/net/beacon-wire.ads); Visual Studio Code.
  * **Status:** Complete (12/01/2026). `Header` and `Telemetry.Reading` have `Alignment => 1`, the size is still 112 bits, and the build stops if either changes.
  * **Time Needed:** 18 hours | **Duration:** 1 week (Nov 30 – Dec 06, 2026).
  * **Costs Associated:** \$0.
  * **Predecessors & Successors:**
    * *Predecessors:* Task 3.6, Milestone 2.
    * *Successors:* Task 4.2, Task 4.3.
  * **⚠ Code Review Changes Required (11/06/2026):**
    * `Beacon.Wire.Header` reports `Alignment = 4`, but it is overlaid on `Byte_Array` slices that can start at any byte. It works on x86, but it is not portable to targets that require aligned access.
      * *Fix:* add `Alignment => 1` to `Header` (and to `Telemetry.Reading` in the demo codec if it reports more than 1), then confirm that `Header'Size` is still 112.
      * *Test guard (added 12/02/2026, from Task 4.2):* `wire_tests` checks `Header'Alignment = 1` and frames encoded and decoded at odd offsets; `codec_tests` checks `Reading'Alignment = 1`. Both pass against this fix. See [`TASK_4_2_VERIFICATION_REPORT.md`](TASK_4_2_VERIFICATION_REPORT.md) §5.

* **Task 4.2: Wire Framing & CRC-32 Unit Test Suite**
  * **Lead Engineer:** Ryan Tomasko (Security & Validation Engineer)
  * **Resources Required:** Automated test runner; CRC test vectors; [`tests/src/wire_tests.adb`](../tests/src/wire_tests.adb); [`demo/src/codec_tests.adb`](../demo/src/codec_tests.adb); Visual Studio Code.
  * **Status:** Complete (12/02/2026). All five review items below are covered, and both `wire_tests` and `codec_tests` pass against Task 4.1's alignment fix. See [`TASK_4_2_VERIFICATION_REPORT.md`](TASK_4_2_VERIFICATION_REPORT.md).
  * **Time Needed:** 16 hours | **Duration:** 1 week (Nov 30 – Dec 06, 2026).
  * **Costs Associated:** \$0.
  * **Predecessors & Successors:**
    * *Predecessors:* Task 4.1.
    * *Successors:* Task 4.3.
  * **⚠ Code Review Changes Required (11/06/2026):** [`tests/src/wire_tests.adb`](../tests/src/wire_tests.adb) has no test for:
    * `Bad_Magic`;
    * a datagram with trailing bytes past the declared `Length`, which must give `Bad_Length`;
    * a payload of exactly `Max_Payload` (1024 bytes), and an invalid `Length` field value (above 1024);
    * a frame whose slice starts at an odd index, which guards the Task 4.1 alignment fix;
    * a `Telemetry.Codecs` round trip, and rejection when `'Valid_Scalars` fails.

* **Task 4.2b: In-Memory Loopback Transport & Bridge Tests**
  * **Lead Engineer:** Hovan Hodges (Core Systems Engineer), reassigned from Ryan Tomasko in the Week 11 status report.
  * **Resources Required:** [`src/net/beacon-transport.ads`](../src/net/beacon-transport.ads); [`src/net/beacon-bridge.adb`](../src/net/beacon-bridge.adb); [`tests/src/`](../tests/src); Visual Studio Code.
  * **Time Needed:** 10 hours | **Duration:** 1 week (Nov 30 – Dec 06, 2026).
  * **Costs Associated:** \$0.
  * **Predecessors & Successors:**
    * *Predecessors:* Task 3.7. (Task 4.1 until 11/30/2026. The loopback carries frames as bytes and never reads the header, and the bridge tests need only the Task 3.7 registration fix.)
    * *Successors:* Task 4.4.
  * **Added 11/06/2026 from the code review** (item U-4 in [`UNSCHEDULED_CHANGES_REPORT.md`](UNSCHEDULED_CHANGES_REPORT.md)):
    * Add `Beacon.Transport.Loopback`: a bounded in-memory frame queue that implements `Send` and `Receive (Timeout)`, so bridge tests do not depend on UDP multicast.
    * Add `tests/src/bridge_tests.adb`: run egress and ingress in one process over the loopback and check the counters exactly. Include a fault-injection transport that raises on `Receive`.
    * Must be ready before Task 4.4, so each bridge fix lands with a deterministic test.

* **Task 4.3: GNAT.Sockets UDP Multicast Transport Tuning**
  * **Lead Engineer:** Praise Jibunor (Network Systems Engineer)
  * **Resources Required:** `GNAT.Sockets` package; local loopback multicast routing; [`src/net/beacon-transport-udp.adb`](../src/net/beacon-transport-udp.adb); Visual Studio Code.
  * **Status:** Complete (12/13/2026). All four review items below are fixed, and CI passed on Linux. `Receive` absorbs a connection reset and counts it in `Receive_Errors`; that path has no test. `Open` also sets `SO_REUSEPORT` where the OS has it, which macOS needs.
  * **Time Needed:** 16 hours | **Duration:** 1 week (Dec 07 – Dec 13, 2026).
  * **Costs Associated:** \$0.
  * **Predecessors & Successors:**
    * *Predecessors:* Task 4.1, Task 4.2.
    * *Successors:* Task 4.4.
  * **⚠ Code Review Changes Required (11/06/2026):** in [`src/net/beacon-transport-udp.adb`](../src/net/beacon-transport-udp.adb):
    * `Receive` creates and closes a `Selector_Type` on every call, which on GNAT means a new internal socket pair 10 times per second per ingress. Create the selector once in `Open` and close it in `Close`, or use a socket receive timeout instead.
    * `Open` leaks the socket if `Bind_Socket` or a `Set_Socket_Option` call raises. Close it in an exception handler and re-raise.
    * `Receive_Socket` can raise `Socket_Error` even after the selector reports data. On Windows, an ICMP "port unreachable" from an earlier send shows up as `WSAECONNRESET`. Decide whether `Receive` absorbs that (returning `Count = 0`) or reports it to the bridge; see Task 4.4.
    * `Send` copies the frame twice, into a zeroed buffer and then through `Unchecked_Conversion`. One overlay is enough.

* **Task 4.4: Bridge Egress & Ingress Task Integration**
  * **Lead Engineer:** Ryan Tomasko (Security & Validation Engineer), reassigned from Praise Jibunor and Hovan Hodges in the Week 13 status report (12/02/2026).
  * **Resources Required:** Ada tasking runtime; [`src/net/beacon-bridge.ads`](../src/net/beacon-bridge.ads) and [`src/net/beacon-bridge.adb`](../src/net/beacon-bridge.adb); Visual Studio Code.
  * **Status:** Complete (12/15/2026, two days after the planned 12/13). Tested on Windows, and Linux CI passed on the task branch the same day. All open review items below are fixed, each with a test except counter saturation, which was checked by inspection. See [`TASK_4_4_VERIFICATION_REPORT.md`](TASK_4_4_VERIFICATION_REPORT.md).
  * **Decisions (12/15/2026, Ryan Tomasko):** (1) `Stop` keeps egress draining, as decided 11/06, and a new `Shutdown` ends it, because a program cannot exit while the task runs; (2) a failure is counted and costs one message, not the task; (3) `Stop` waits until neither task will use the transport again.
  * **Time Needed:** 18 hours | **Duration:** 1 week (Dec 07 – Dec 13, 2026).
  * **Costs Associated:** \$0.
  * **Predecessors & Successors:**
    * *Predecessors:* Task 3.7, Task 4.2b, Task 4.3.
    * *Successors:* Task 4.6, Milestone 4. (Task 4.5 until 12/08/2026.)
  * **⚠ Code Review Changes Required (11/06/2026):** in [`src/net/beacon-bridge.adb`](../src/net/beacon-bridge.adb):
    * **Registration race (bug):** `Create_Subscriber` and `Create_Publisher` run after the `accept Start` finishes, so they run alongside the caller. `Start_Egress` returns before the egress subscriber is registered. This breaks the "register before any `Publish`, from one task" rule:
      * `net_publisher` can lose its first readings;
      * two registrations at once can collide on `Registered`;
      * the `Pre` on `Start_Egress` checks a count that is out of date.
      * *Fix:* move both calls inside the `accept` body. With the Task 3.7 lockdown, `Start_Egress` must also run before the first `Publish`; the precondition on `Create_Subscriber` now enforces that.
      * **Done in Task 3.7 (11/16/2026):** both calls are inside the `accept` bodies and `Start_Egress` has `Pre => not Local.Is_Locked`. It was moved forward because, with the lock, losing this race made the egress task fail its precondition and end silently, which would have broken the CI UDP step before Task 4.4.
    * **Use after free once `Stop` is called (bug):** the egress `Sub` lives on the task's stack, but the topic registry keeps an access value to it after the task ends. Any later `Publish` uses freed memory, and a `Reliable` egress that nobody drains blocks the publisher forever.
      * *Fix (decided 11/06/2026):* declare the egress subscriber at library level inside the bridge body, so the registry never points at freed memory. After `Stop`, the egress task keeps draining and discarding messages instead of ending, so a `Reliable` egress can never block the publisher. `Subscriber` is discriminated by `Mode`, so the egress `Mode` moves from `Start_Egress` to a generic formal of `Beacon.Bridge`. The Task 3.7 `Delete_Subscriber` cannot be used here, because the registry is locked by the time `Stop` runs.
    * **Tasks die silently (bug):** neither task body has an exception handler. A `Socket_Error` (see Task 4.3) or a `Constraint_Error` from a user `Serialize` stops the task, and nothing records it.
      * *Fix:* add handlers that record the failure (a status function or counter) and, for egress, keep draining, so a `Reliable` publisher cannot be blocked.
    * **Lost ingress messages are not counted:** the `Accepted` result of `Try_Publish` is ignored, so a message dropped because a local `Reliable` subscriber was full is never counted. Add a counter next to `Rejected_Frames` and `Sequence_Gaps`.
    * **No guard on a second start:** a second `Start_Egress` or `Start_Ingress` silently replaces the first task. Add `Pre` conditions or a state check.
    * `Rejected` and `Gaps` use plain `+ 1` and will raise `Constraint_Error` after 2³¹ events. Saturate them as `Drops` is.
    * Egress busy-polls with a 1 ms delay. The bridge is desktop-only (full runtime), so egress can block on the timed `Receive` from `Beacon.Topic.Timed` (Task 3.4) instead, which removes the polling and the added latency.
    * Test each fix with the loopback transport and `bridge_tests` from Task 4.2b.

* **Task 4.5: Implement Cross-Process UDP Publish-Receive**
  * **Lead Engineer:** Hovan Hodges (Core Systems Engineer), reassigned from Praise Jibunor in the Week 13 status report (12/02/2026).
  * **Resources Required:** 2 terminal processes on host; [`demo/src/net_publisher.adb`](../demo/src/net_publisher.adb) and [`demo/src/net_subscriber.adb`](../demo/src/net_subscriber.adb); Visual Studio Code.
  * **Time Needed:** 18 hours | **Duration:** 1 week (Dec 07 – Dec 13, 2026; was Dec 14 – Dec 20, 2026; moved 12/08/2026).
  * **Costs Associated:** \$0.
  * **Predecessors & Successors:**
    * *Predecessors:* Task 3.7. (Task 4.4 until 12/08/2026. The demos build on the bridge and UDP transport as they are now, which register safely since Task 3.7, so this task does not wait for the Task 4.3 and 4.4 fixes.)
    * *Successors:* Task 4.6, Milestone 3, Milestone 4.
  * **Coordination with Task 4.4 (12/08/2026):** both tasks run in Week 14, and Task 4.4 changes the bridge interface: the egress `Mode` moves from `Start_Egress` to a generic formal of `Beacon.Bridge`. If Task 4.4 lands after the demos, it updates the demo calls in the same change, so CI stays green. If it lands first, the demos use the new interface.
  * **Status:** Complete (12/16/2026, three days after the planned 12/13). Tested on Windows, and CI passed on Ubuntu and Windows. Readings go one way and Start/Stop commands the other, over UDP between two processes, and each program checks its own run. See [`TASK_4_5_VERIFICATION_REPORT.md`](TASK_4_5_VERIFICATION_REPORT.md).
  * **Decisions (12/16/2026, Hovan Hodges):** (1) the return flow is `Command` (Start, Stop), so the publisher waits for a subscriber; (2) one port per topic; (3) the demo keeps a `Best_Effort` egress, and `Beacon.Bridge` gains `Egress_Drops` to count what its queue drops; (4) simulated packet loss, promised for Milestone 3, is a library transport, `Beacon.Transport.Lossy`.

* **Task 4.6: Headless Cross-Process CI Verification Test**
  * **Lead Engineer:** Hovan Hodges (Core Systems Engineer), reassigned from Ryan Tomasko on 12/08/2026.
  * **Resources Required:** GitHub Actions Ubuntu/Windows runners; bash/PowerShell automation scripts; [`.github/workflows/ci.yml`](../.github/workflows/ci.yml); Visual Studio Code.
  * **Time Needed:** 16 hours | **Duration:** 1 week (Dec 14 – Dec 20, 2026).
  * **Costs Associated:** \$0.
  * **Predecessors & Successors:**
    * *Predecessors:* Task 4.4, Task 4.5. (Task 4.5 only until 12/08/2026. Task 4.5 no longer follows Task 4.4, and this step asserts on the counters Task 4.4 adds.)
    * *Successors:* Task 5.1, Milestone 3.
  * **⚠ Code Review Changes Required (11/06/2026):** the current CI UDP step (`grep -q "done, 200 readings"`) can fail intermittently. The cause is the Task 4.4 registration race (the first readings are published before the egress subscriber exists), not UDP loss. Land the Task 4.4 fix first, then assert on the counters (`Sequence_Gaps`, rejected frames, and the new ingress-drop counter), not on a fixed total.
    * **Changed 12/16/2026:** the test asserts on the counters *and* on the exact total. Counters alone also pass when nothing arrives, or when the first or last frames are lost. The reason against a fixed total is gone: since Task 4.5 the publisher waits for the subscriber's `Start`.
  * **Status:** Complete (12/16/2026, four days before the planned 12/20). Both CI jobs, Ubuntu and Windows, [passed on the first run](https://github.com/H000V/GCU-beacon/actions/runs/49903106998). See [`TASK_4_6_VERIFICATION_REPORT.md`](TASK_4_6_VERIFICATION_REPORT.md).
  * **Decisions (12/16/2026, Hovan Hodges):** (1) a pass needs every counter at 0 and every reading from 1 to the expected count; (2) the programs decide, by exit status, and the script only runs them; (3) the test runs on Ubuntu and Windows; (4) one lost frame fails the run, with no retry.

* **Milestone 3: Cross-Process UDP Demo**
  * **Lead Engineer:** Full Team
  * **Resources Required:** Git version control; GitHub Releases; Visual Studio Code.
  * **Status:** Complete (12/16/2026, four days before the planned 12/20). Released as [`v0.2.0-udp`](https://github.com/H000V/GCU-beacon/releases/tag/v0.2.0-udp), a GitHub pre-release; release notes in [`CHANGELOG.md`](../CHANGELOG.md). Packet loss is simulated by `Beacon.Transport.Lossy`, and the cross-process test in CI checks that the loss is noticed. [`v0.2.1-udp`](https://github.com/H000V/GCU-beacon/releases/tag/v0.2.1-udp), released the same day, fixes a queue in the demo that was too small on Windows; use that one.
  * **Time Needed:** 6 hours | **Duration:** 1 week (Dec 14 – Dec 20, 2026).
  * **Costs Associated:** \$0.
  * **Predecessors & Successors:**
    * *Predecessors:* Task 4.5, Task 4.6.
    * *Successors:* Task 5.1 (Spring 2027).
  * **Milestone change (12/08/2026):** Milestone 3 was planned as a live demonstration over Google Meet. No meeting is held now: the demo, the two-process publisher and subscriber from Task 4.5, ships in a tagged release. The release is the annotated tag `v0.2.0-udp` on the commit that sets the three crate versions to `0.2.0-udp`, created only after the full CI workflow (including the Task 4.6 cross-process step) passes on that commit, and published as a GitHub pre-release with release notes in [`CHANGELOG.md`](../CHANGELOG.md), as for `v0.1.0-inproc` (Task 3.6). The next commit moves the crates to `0.3.0-dev`.

---

### Phase 5: Serial Transport & Fall Finish (Week 15: Dec 14 – Dec 18, 2026; serial transport in Spring 2027)

* **Task 5.1: Serial Transport Architecture & Stream Framing**
  * **Lead Engineer:** Praise Jibunor (Network Systems Engineer)
  * **Resources Required:** COBS/SLIP framing algorithms; serial interface specifications; [`src/net/`](../src/net); Visual Studio Code.
  * **Time Needed:** 22 hours | **Duration:** 1 week in Spring 2027, dated in the end-of-fall re-plan (was Dec 14 – Dec 20, 2026; moved 11/30/2026).
  * **Costs Associated:** \$0.
  * **Predecessors & Successors:**
    * *Predecessors:* Task 4.6, Milestone 3.
    * *Successors:* Task 5.2.

* **Task 5.2: Serial Virtual Port Loopback & Recovery Tests**
  * **Lead Engineer:** Ryan Tomasko (Security & Validation Engineer) & Praise Jibunor (Network Systems Engineer)
  * **Resources Required:** Virtual serial port emulator (`socat` / `com0com`); noise injection harness.
  * **Time Needed:** 18 hours | **Duration:** 1 week in Spring 2027, dated in the end-of-fall re-plan (was Dec 14 – Dec 20, 2026; moved 11/30/2026).
  * **Costs Associated:** \$0.
  * **Predecessors & Successors:**
    * *Predecessors:* Task 5.1.
    * *Successors:* Spring Semester (Phase 6).

* **Milestone 4: Design Review Presentation 2**
  * **Lead Engineer:** Full Team
  * **Resources Required:** Microsoft PowerPoint.
  * **Time Needed:** 8 hours | **Duration:** 4 days (Dec 14 – Dec 18, 2026).
  * **Costs Associated:** \$0.
  * **Predecessors & Successors:**
    * *Predecessors:* Task 4.4, Task 4.5.
    * *Successors:* Spring Semester (Phase 6: SPARK Silver Proof & Alire Distribution).
  * **Schedule note (11/30/2026, replaces the 11/06 note):** Milestone 3 now ends on Dec 20, two days after this presentation, so Milestone 4 follows Task 4.4. It presents the UDP work (Tasks 4.5 and 4.6) as it stands on Dec 18, and the serial transport as planned for spring.
  * **Schedule note (12/08/2026):** Task 4.5 moved to Week 14 (Dec 07 – Dec 13), so Milestone 4 now also follows it and presents the finished two-process demo. Task 4.6 is still shown as it stands on Dec 18.

---

### Phase 6 Additions (Spring 2027): Publish API Work from the 11/20 Stakeholder Meeting

**Added 12/08/2026.** These four tasks come from the action items of the 11/20/2026 meeting with Olivier Henley (AdaCore), recorded in [`STAKEHOLDER_MEETING_2026_11_20.md`](STAKEHOLDER_MEETING_2026_11_20.md). The table of policies, delivery modes and publish forms in [`ARCHITECTURE.md`](../ARCHITECTURE.md), written the same day, specifies the behavior they build. The tasks are lettered so they do not clash with the P6.1–P6.5 sections of [`beacon.gantt`](beacon.gantt). Tasks 6.A and 6.B are independent, Task 6.C needs both, and Task 6.D needs all three. Leads, hours and dates are set in the end-of-fall re-plan.

* **Task 6.A: Two-Pass Fan-Out in `Publish`**
  * **Lead Engineer:** Assigned in the end-of-fall re-plan.
  * **Resources Required:** [`src/beacon-topic.ads`](../src/beacon-topic.ads) and [`src/beacon-topic.adb`](../src/beacon-topic.adb); [`tests/src/topic_tests.adb`](../tests/src/topic_tests.adb) and [`tests/src/topic_soak_tests.adb`](../tests/src/topic_soak_tests.adb); [`jorvik/src/jorvik_check.adb`](../jorvik/src/jorvik_check.adb); Visual Studio Code.
  * **Time Needed:** Estimated in the end-of-fall re-plan | **Duration:** Spring 2027, dated in the end-of-fall re-plan.
  * **Costs Associated:** \$0.
  * **Predecessors & Successors:**
    * *Predecessors:* None.
    * *Successors:* Task 6.C, Task 6.D.
  * **Source:** 11/20/2026 meeting action item "Add two-pass fan-out to `Publish`, then remove the subscriber-order caveat from `ARCHITECTURE.md`."

* **Task 6.B: Per-Subscriber `Skipped` Counter**
  * **Lead Engineer:** Assigned in the end-of-fall re-plan.
  * **Resources Required:** [`src/beacon-topic.ads`](../src/beacon-topic.ads) and [`src/beacon-topic.adb`](../src/beacon-topic.adb); [`tests/src/topic_tests.adb`](../tests/src/topic_tests.adb); [`jorvik/src/jorvik_check.adb`](../jorvik/src/jorvik_check.adb); Visual Studio Code.
  * **Time Needed:** Estimated in the end-of-fall re-plan | **Duration:** Spring 2027, dated in the end-of-fall re-plan.
  * **Costs Associated:** \$0.
  * **Predecessors & Successors:**
    * *Predecessors:* None.
    * *Successors:* Task 6.C, Task 6.D.
  * **Source:** 11/20/2026 meeting action item "Add a `Skipped` counter per subscriber."

* **Task 6.C: `Timed_Publish` with One Deadline**
  * **Lead Engineer:** Assigned in the end-of-fall re-plan.
  * **Resources Required:** [`src/beacon-topic-timed.ads`](../src/beacon-topic-timed.ads) and [`src/beacon-topic-timed.adb`](../src/beacon-topic-timed.adb); [`src/beacon-topic.ads`](../src/beacon-topic.ads) and [`src/beacon-topic.adb`](../src/beacon-topic.adb); [`tests/src/topic_timed_tests.adb`](../tests/src/topic_timed_tests.adb); Visual Studio Code.
  * **Time Needed:** Estimated in the end-of-fall re-plan | **Duration:** Spring 2027, dated in the end-of-fall re-plan.
  * **Costs Associated:** \$0.
  * **Predecessors & Successors:**
    * *Predecessors:* Task 6.A, Task 6.B.
    * *Successors:* Task 6.D.
  * **Source:** 11/20/2026 meeting action item "Add `Timed_Publish` in `Beacon.Topic.Timed`, with one absolute deadline for the whole fan-out."

* **Task 6.D: Per-Topic Delivery Policy (Partial or All-or-Nothing)**
  * **Lead Engineer:** Assigned in the end-of-fall re-plan.
  * **Resources Required:** [`src/beacon.ads`](../src/beacon.ads); [`src/beacon-topic.ads`](../src/beacon-topic.ads) and [`src/beacon-topic.adb`](../src/beacon-topic.adb); [`src/beacon-topic-timed.adb`](../src/beacon-topic-timed.adb); [`tests/src/`](../tests/src); [`jorvik/src/jorvik_check.adb`](../jorvik/src/jorvik_check.adb); [`ARCHITECTURE.md`](../ARCHITECTURE.md); Visual Studio Code.
  * **Time Needed:** Estimated in the end-of-fall re-plan | **Duration:** Spring 2027, dated in the end-of-fall re-plan.
  * **Costs Associated:** \$0.
  * **Predecessors & Successors:**
    * *Predecessors:* Task 6.A, Task 6.B, Task 6.C.
    * *Successors:* None yet; set in the end-of-fall re-plan.
  * **Source:** 11/20/2026 meeting action item "Settle Open Decision 1 by making partial vs. all-or-nothing a **topic-level** policy."

---

### Complete Work Breakdown Structure Matrix

| Phase | Task ID | Task / Milestone Title | Lead Engineer | Time Needed | Duration | Predecessors | Successors |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Phase 1** | Task 1.1 | Toolchain Setup & Build Verification | Hovan Hodges / Team | 6 hrs | Sep 28 – Oct 04 | None | Task 1.2, 1.3 |
| | Task 1.2 | Audit Seed Repository | Hovan Hodges | 20 hrs | Sep 28 – Oct 11 | Task 1.1 | Task 1.3 |
| | Task 1.3 | Resolve Open Design Decisions | Full Team | 12 hrs | Oct 05 – Oct 18 | Task 1.1, 1.2 | Task 2.1, 2.2, M1 |
| **Phase 2** | Task 2.1 | Implement Timed Receive in Topic Body | Hovan Hodges | 12 hrs | Oct 19 – Oct 25 | Task 1.3 | Task 2.2, 2.3 |
| | Task 2.2 | Timed Receive Unit Tests & Timeout Checks | Praise Jibunor | 12 hrs | Oct 19 – Oct 25 | Task 1.3, 2.1 | Task 2.3 |
| | **Milestone 1** | **Design Review Presentation 1** | **Full Team** | **8 hrs** | **Oct 19 – Oct 22** | **Task 1.3** | **Task 2.3** |
| | Task 2.3 | Harden Protected Queue Entry Barriers | Hovan Hodges | 10 hrs | Oct 26 – Nov 01 | Task 2.1, M1 | Task 2.4, 3.1 |
| | Task 2.4 | Implement Multi-Task Blocking-Publish Test | Praise Jibunor | 16 hrs | Oct 26 – Nov 01 | Task 2.3 | Task 3.1 |
| **Phase 3** | Task 3.1 | Verify Best-Effort Drop-Oldest | Hovan Hodges | 12 hrs | Nov 02 – Nov 08 | Task 2.3, 2.4 | Task 3.2 |
| | Task 3.2 | Drop-Oldest Invariant & Property Tests | Ryan Tomasko | 16 hrs | Nov 02 – Nov 08 | Task 3.1 | Task 3.3 |
| | Task 3.3 | Multi-Task Sustained Soak Stress Test | Ryan Tomasko | 20 hrs | Nov 09 – Nov 15 | Task 3.2 | Task 3.4, 3.5 |
| | Task 3.4 | Zero-Heap & Embedded Jorvik Audit | Hovan Hodges | 24 hrs | Nov 09 – Nov 15 | Task 3.3 | Task 3.5, 3.7 |
| | Task 3.5 | Expand Flight Telemetry Demo | Praise Jibunor | 20 hrs | Nov 16 – Nov 22 | Task 3.3, 3.4 | Task 3.6, M2 |
| | Task 3.6 | Tag In-Process Release v0.1.0-inproc | Hovan Hodges / Team | 14 hrs | Nov 16 – Nov 22 | Task 3.5, 3.7 | Task 4.1, M2 |
| | Task 3.7 | Subscriber Lifecycle & Registry Lockdown | Hovan Hodges | 12 hrs | Nov 16 – Nov 22 | Task 3.4 | Task 3.6, 4.4, 4.5 |
| | **Milestone 2** | **In-Process Backend Demo** | **Full Team** | **4 hrs** | **Nov 16 – Nov 22** | **Task 3.5, 3.6** | **Task 4.1** |
| **Phase 4** | Task 4.1 | Wire Header Representation Clauses Layout | Praise Jibunor | 18 hrs | Nov 30 – Dec 06 | Task 3.6, M2 | Task 4.2, 4.3 |
| | Task 4.2 | Wire Framing & CRC-32 Unit Test Suite | Ryan Tomasko | 16 hrs | Nov 30 – Dec 06 | Task 4.1 | Task 4.3 |
| | Task 4.2b | In-Memory Loopback Transport & Bridge Tests | Hovan Hodges | 10 hrs | Nov 30 – Dec 06 | Task 3.7 | Task 4.4 |
| | Task 4.3 | GNAT.Sockets UDP Multicast Transport Tuning | Praise Jibunor | 16 hrs | Dec 07 – Dec 13 | Task 4.1, 4.2 | Task 4.4 |
| | Task 4.4 | Bridge Egress & Ingress Task Integration | Ryan Tomasko | 18 hrs | Dec 07 – Dec 13 | Task 3.7, 4.2b, 4.3 | Task 4.6, M4 |
| | Task 4.5 | Implement Cross-Process UDP Publish-Receive | Hovan Hodges | 18 hrs | Dec 07 – Dec 13 | Task 3.7 | Task 4.6, M3, M4 |
| | Task 4.6 | Headless Cross-Process CI Verification Test | Hovan Hodges | 16 hrs | Dec 14 – Dec 20 | Task 4.4, 4.5 | Task 5.1, M3 |
| | **Milestone 3** | **Cross-Process UDP Demo** | **Full Team** | **6 hrs** | **Dec 14 – Dec 20** | **Task 4.5, Task 4.6** | **Task 5.1 (Spring 2027)** |
| **Phase 5** | Task 5.1 | Serial Transport Architecture & Stream Framing | Praise Jibunor | 22 hrs | Spring 2027 (re-plan) | Task 4.6, M3 | Task 5.2 |
| | Task 5.2 | Serial Virtual Port Loopback & Recovery Tests | Ryan Tomasko & Praise Jibunor | 18 hrs | Spring 2027 (re-plan) | Task 5.1 | Spring 2027 |
| | **Milestone 4** | **Design Review Presentation 2** | **Full Team** | **8 hrs** | **Dec 14 – Dec 18** | **Task 4.4, 4.5** | **Spring 2027** |
| **Phase 6** | Task 6.A | Two-Pass Fan-Out in `Publish` | TBD (re-plan) | TBD | Spring 2027 (re-plan) | None | Task 6.C, 6.D |
| | Task 6.B | Per-Subscriber `Skipped` Counter | TBD (re-plan) | TBD | Spring 2027 (re-plan) | None | Task 6.C, 6.D |
| | Task 6.C | `Timed_Publish` with One Deadline | TBD (re-plan) | TBD | Spring 2027 (re-plan) | Task 6.A, 6.B | Task 6.D |
| | Task 6.D | Per-Topic Delivery Policy | TBD (re-plan) | TBD | Spring 2027 (re-plan) | Task 6.A, 6.B, 6.C | Re-plan |
