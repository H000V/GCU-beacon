# Project Beacon: Work Breakdown Structure (WBS) & Fall 2026 Schedule
## Comprehensive Task Catalog, Ownership & Dependency Tree (Weeks 1–15: Sep 07 – Dec 20, 2026)

**Project:** Beacon: Typed Publish-Subscribe Messaging Library in Ada  
**Course:** STG-455: Capstone Project I — Grand Canyon University  
**Sponsor:** AdaCore (GNAT Academic Program - GAP)  
**Engineering Team:**  
* **Hovan Hodges:** Core Systems Engineer *(Architecture, Generics & Formal Proofs)*  
* **Ryan Tomasko:** Security & Validation Engineer *(Security Hardening, Unit/Soak Testing, Invariants & Verification)*  
* **Praise Jibunor:** Network Systems Engineer *(Wire Framing, Transports, Multicast & Bridges)*  
**Repository:** [`GCU-beacon`](..)  

---

## Executive Summary of Phases

```mermaid
flowchart LR
    P1["Phase 1: Environment & Decisions<br/><i>Weeks 1–6 (Sep 07 – Oct 18)</i>"]
    P2["Phase 2: Timed Receive & Design Review 1<br/><i>Weeks 7–8 (Oct 19 – Nov 01)</i>"]
    P3["Phase 3: In-Process Soak & v0.1.0 Tag<br/><i>Weeks 9–11 (Nov 02 – Nov 22)</i>"]
    BRK["Thanksgiving Break<br/><i>Week 12 (Nov 23 – Nov 29)</i>"]
    P4["Phase 4: Wire Protocol & UDP Bridge<br/><i>Weeks 13–15 (Nov 30 – Dec 20)</i>"]
    P5["Phase 5: Design Review 2 (Dec 18)<br/><i>Serial transport moved to Spring 2027</i>"]

    P1 --> P2 --> P3 --> BRK --> P4 --> P5
```

---

## Detailed Task Breakdown & Ownership

### Phase 1: Environment Setup & Design Decisions (Weeks 1–6: Sep 07 – Oct 18, 2026)

* **Task 1.1: Toolchain Setup & Build Verification**
  * **Lead Engineer:** Hovan Hodges (Core Systems Engineer) with Full Team
  * **Description:** Install and configure the native Ada development environment, verifying builds using the Alire package manager and GNAT 2022 compiler toolchain.
  * **Resources Required:** Alire 2.1+ package manager; native GNAT 2022 compiler toolchain (`gnat_native 14+`); GitHub repository ([`GCU-beacon`](..)).
  * **Time Needed:** 6 hours (2 hrs/member across 3 team members) | **Duration:** 1 week (Sep 28 – Oct 04, 2026).
  * **Costs Associated:** \$0.
  * **Predecessors & Successors:**
    * *Predecessors:* None (Project Initiation).
    * *Successors:* Task 1.2, Task 1.3.

* **Task 1.2: Audit Seed Repository**
  * **Lead Engineer:** Hovan Hodges (Core Systems Engineer)
  * **Description:** Perform initial code review and baseline audit of the provided Ada seed codebase to verify generic packaging, zero-heap constraints, and baseline test suite.
  * **Resources Required:** Native GNAT 2022 compiler toolchain (`gnat_native 14+`); GitHub repository ([`GCU-beacon`](..)); Visual Studio Code.
  * **Time Needed:** 20 hours | **Duration:** 2 weeks (Sep 28 – Oct 11, 2026).
  * **Costs Associated:** \$0.
  * **Predecessors & Successors:**
    * *Predecessors:* Task 1.1.
    * *Successors:* Task 1.3.

* **Task 1.3: Resolve Open Design Decisions**
  * **Lead Engineer:** Full Engineering Team (Hovan Hodges, Ryan Tomasko, Praise Jibunor)
  * **Description:** Conduct stakeholder trade study consultations with Olivier Henley (AdaCore) and Steven Faulkner (GCU) to resolve open architectural decisions (e.g. timed receive, publisher registry lockdown, configurable `Try_Publish` policy).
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
  * **Description:** Implement non-infinite `Receive` procedure with timeout using `Ada.Real_Time.Time_Span`, preventing subscriber task starvation.
  * **Resources Required:** GNAT 2022 compiler; Ada tasking runtime; [`src/beacon-topic.ads`](../src/beacon-topic.ads) and [`src/beacon-topic.adb`](../src/beacon-topic.adb); Visual Studio Code.
  * **Time Needed:** 12 hours | **Duration:** 1 week (Oct 19 – Oct 25, 2026).
  * **Costs Associated:** \$0.
  * **Predecessors & Successors:**
    * *Predecessors:* Task 1.3.
    * *Successors:* Task 2.2, Task 2.3.

* **Task 2.2: Timed Receive Unit Tests & Timeout Checks**
  * **Lead Engineer:** Praise Jibunor (Network Systems Engineer)
  * **Description:** Create dedicated automated unit test cases in the Ada unit test executable validating timeout expiration, successful item retrieval, and timeout unblocking behavior.
  * **Resources Required:** Unit test framework; [`tests/src/topic_tests.adb`](../tests/src/topic_tests.adb); Visual Studio Code.
  * **Time Needed:** 12 hours | **Duration:** 1 week (Oct 19 – Oct 25, 2026).
  * **Costs Associated:** \$0.
  * **Predecessors & Successors:**
    * *Predecessors:* Task 1.3, Task 2.1.
    * *Successors:* Task 2.3.

* **Milestone 1: Design Review Presentation 1**
  * **Lead Engineer:** Full Engineering Team
  * **Description:** Deliver formal 15-minute Design Review Presentation covering design concepts, requirements traceability, and Pugh architectural trade study to faculty and mentors.
  * **Resources Required:** Microsoft PowerPoint; Presentation Slides ([`docs/PRESENTATION_SLIDES.md`](PRESENTATION_SLIDES.md)).
  * **Time Needed:** 8 hours | **Duration:** 4 days (Oct 19 – Oct 22, 2026).
  * **Costs Associated:** \$0.
  * **Predecessors & Successors:**
    * *Predecessors:* Task 1.3.
    * *Successors:* Task 2.3.
  * **Schedule note (11/06/2026):** the presentation on Oct 22 covered the design from Task 1.3. Tasks 2.1 and 2.2 finished on Oct 25, after it, so they are no longer listed as its predecessors.

* **Task 2.3: Harden Protected Queue Entry Barriers**
  * **Lead Engineer:** Hovan Hodges (Core Systems Engineer)
  * **Description:** Audit and harden Ada Protected Object entry barriers with Ceiling Priority Protocol, verifying thread synchronization and boundary safety under high task concurrency.
  * **Resources Required:** GNAT tasking runtime with Ceiling Priority Protocol; GDB debugger; [`src/beacon-topic.adb`](../src/beacon-topic.adb); Visual Studio Code.
  * **Time Needed:** 10 hours | **Duration:** 1 week (Oct 26 – Nov 01, 2026).
  * **Costs Associated:** \$0.
  * **Predecessors & Successors:**
    * *Predecessors:* Task 2.1, Milestone 1.
    * *Successors:* Task 2.4, Task 3.1.

* **Task 2.4: Implement Multi-Task Blocking-Publish Test**
  * **Lead Engineer:** Praise Jibunor (Network Systems Engineer)
  * **Description:** Implement multi-threaded test runner verifying that publisher tasks block on saturated reliable subscriber queues and properly resume upon consumer drain without memory loss.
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
  * **Description:** Verify ring buffer overwrite-oldest pointer arithmetic in [`src/beacon-queue.adb`](../src/beacon-queue.adb) to guarantee accurate drop counting and zero corruption. Paper inductive proof written and Ada `Type_Invariant` contract checked at runtime; `gnatprove --mode=all` on the [`prove/prove.gpr`](../prove/prove.gpr) harness (run in CI) proves all 71/71 `Beacon.Queue` checks (absence of runtime errors for every `Depth`, i.e. SPARK Silver; the ring type invariant including buffer initialization via `Relaxed_Initialization`, and `Count` contracts); FIFO element ordering is tested, not proven (see [`docs/TASK_3_1_VERIFICATION_REPORT.md`](TASK_3_1_VERIFICATION_REPORT.md)).
  * **Resources Required:** GNAT tracing utilities; GNATprove; [`src/beacon-queue.adb`](../src/beacon-queue.adb); Visual Studio Code.
  * **Time Needed:** 12 hours | **Duration:** 1 week (Nov 02 – Nov 08, 2026).
  * **Costs Associated:** \$0.
  * **Predecessors & Successors:**
    * *Predecessors:* Task 2.3, Task 2.4.
    * *Successors:* Task 3.2.

* **Task 3.2: Drop-Oldest Invariant & Property Tests**
  * **Lead Engineer:** Ryan Tomasko (Security & Validation Engineer)
  * **Description:** Build property-based randomized test generators to stress test ring buffer wrap-around, head/tail consistency, and FIFO sequence preservation. **Complete (11/07/2026):** [`tests/src/queue_property_tests.adb`](../tests/src/queue_property_tests.adb) checks `Beacon.Queue` against a reference model after every step: FIFO order, drop-oldest, ring invariant, fill level, drop accounting and contracts. It runs 1,000,000 ops at each of 12 depths with a fixed seed, in CI. It caught all 4 seeded ring bugs (see [`docs/TASK_3_2_VERIFICATION_REPORT.md`](TASK_3_2_VERIFICATION_REPORT.md)).
  * **Resources Required:** Randomized model-based test generator (hand-rolled, `Ada.Numerics.Discrete_Random`); [`tests/src/`](../tests/src); Visual Studio Code.
  * **Time Needed:** 16 hours | **Duration:** 1 week (Nov 02 – Nov 08, 2026).
  * **Costs Associated:** \$0.
  * **Predecessors & Successors:**
    * *Predecessors:* Task 3.1.
    * *Successors:* Task 3.3.

* **Task 3.3: Multi-Task Sustained Soak Stress Test**
  * **Lead Engineer:** Ryan Tomasko (Security & Validation Engineer)
  * **Description:** Subject the in-process core to sustained high-frequency load (e.g. 1 kHz publish rate) to verify memory stability, zero latency spikes, and the invariant `Dropped(Reliable) = 0`. **Complete (11/15/2026):** [`tests/src/topic_soak_tests.adb`](../tests/src/topic_soak_tests.adb) runs a 1 kHz soak, then a `Publish` flood and a `Try_Publish` flood at the same time, with stalling and fast subscribers of both modes. It checks that every Reliable message arrives once and in order, `Dropped(Reliable) = 0`, exact Best_Effort drop accounting, and no corruption. It runs in CI (about 16 s). A 600 s run plus two 5,000,000-message floods passed with no memory growth, and the suite caught all 4 seeded `Beacon.Topic` bugs. Latency is measured and reported, not gated: the Windows timer tick (about 16 ms) dominates desktop timing (see [`docs/TASK_3_3_VERIFICATION_REPORT.md`](TASK_3_3_VERIFICATION_REPORT.md)).
  * **Resources Required:** High-load multi-threaded test environment; CPU utilization monitor (`Ada.Execution_Time` per task, plus an in-test monitor task); [`tests/src/topic_soak_tests.adb`](../tests/src/topic_soak_tests.adb); Visual Studio Code.
  * **Time Needed:** 20 hours | **Duration:** 1 week (Nov 09 – Nov 15, 2026).
  * **Costs Associated:** \$0.
  * **Predecessors & Successors:**
    * *Predecessors:* Task 3.2.
    * *Successors:* Task 3.4, Task 3.5.

* **Task 3.4: Zero-Heap & Embedded Jorvik Audit**
  * **Lead Engineer:** Hovan Hodges (Core Systems Engineer)
  * **Description:** Profile core memory footprint using `gnatmem` and verify zero dynamic allocation in `src/` to ensure full compliance with the Ada Jorvik profile. **Code complete (11/12/2026):** the core builds and runs under `pragma Profile (Jorvik)` with `No_Allocators`, `No_Implicit_Heap_Allocations` and `No_Secondary_Stack` ([`jorvik/jorvik.gpr`](../jorvik/jorvik.gpr), in CI). `gnatmem` was not available, so compile-time restrictions replace it; nothing was run on an embedded runtime (see [`docs/TASK_3_4_VERIFICATION_REPORT.md`](TASK_3_4_VERIFICATION_REPORT.md)).
  * **Resources Required:** GNAT Jorvik embedded runtime; `gnatmem` heap profiling utility; `-fstack-check` compiler diagnostics; [`beacon.gpr`](../beacon.gpr); Visual Studio Code.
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
  * **Description:** Enhance the in-process demonstration app with multi-rate telemetry topics simulating satellite flight instruments and control loops. **Complete (11/16/2026):** [`demo/src/inproc_demo.adb`](../demo/src/inproc_demo.adb) runs a small satellite for two seconds on four topics: attitude (about 1 kHz, Best_Effort), the attitude controller's wheel commands (about 100 Hz, Best_Effort), ground commands (about 10 Hz, Reliable) and power (about 5 Hz, Reliable). Ten checks cover in-order, loss-free Reliable delivery, newest-value Best_Effort delivery, the control loop rate and freshness, and the Safe mode command. The demo exits non-zero on any failure and runs in CI.
  * **Resources Required:** Flight simulation models; [`demo/src/inproc_demo.adb`](../demo/src/inproc_demo.adb) and [`demo/src/telemetry.ads`](../demo/src/telemetry.ads); Visual Studio Code.
  * **Time Needed:** 20 hours | **Duration:** 1 week (Nov 16 – Nov 22, 2026).
  * **Costs Associated:** \$0.
  * **Predecessors & Successors:**
    * *Predecessors:* Task 3.3, Task 3.4.
    * *Successors:* Task 3.6, Milestone 2.

* **Task 3.6: Tag In-Process Release v0.1.0-inproc**
  * **Lead Engineer:** Full Engineering Team (Lead: Hovan Hodges)
  * **Description:** Package and tag the verified in-process core release in Git, establishing the milestone baseline for subsequent network transports. **Complete (11/18/2026):** annotated tag `v0.1.0-inproc` on the commit that sets the three crate versions to `0.1.0-inproc`, created only after the full CI workflow passed on that commit, and published as a GitHub pre-release. Release notes are in [`CHANGELOG.md`](../CHANGELOG.md). The release covers the in-process core (`src/`); `src/net/` ships as an experimental preview. The next commit moves the crates to `0.2.0-dev`.
  * **Resources Required:** Git version control.
  * **Time Needed:** 14 hours | **Duration:** 1 week (Nov 16 – Nov 22, 2026).
  * **Costs Associated:** \$0.
  * **Predecessors & Successors:**
    * *Predecessors:* Task 3.5, Task 3.7.
    * *Successors:* Task 4.1, Milestone 2.

* **Task 3.7: Subscriber Lifecycle & Registry Lockdown**
  * **Lead Engineer:** Hovan Hodges (Core Systems Engineer)
  * **Description:** Add registry lockdown (FR-07) and a `Delete_Subscriber` that works only before the first `Publish`, so the subscriber registry is static once publishing begins and can never hold a dangling access value. **Complete (11/16/2026):** `Is_Locked`, `Delete_Subscriber` and the lock are in [`src/beacon-topic.ads`](../src/beacon-topic.ads). The preconditions of `Beacon.Topic` are now checked in every build (`pragma Assertion_Policy (Pre => Check)` inside the generic), so the lock cannot be compiled out. Thirteen new checks in [`tests/src/topic_tests.adb`](../tests/src/topic_tests.adb) and three in [`jorvik/src/jorvik_check.adb`](../jorvik/src/jorvik_check.adb) cover it. The Task 4.4 registration race was fixed here as well (see Task 4.4).
  * **Resources Required:** GNAT 2022 compiler; [`src/beacon-topic.ads`](../src/beacon-topic.ads) and [`src/beacon-topic.adb`](../src/beacon-topic.adb); [`tests/src/topic_tests.adb`](../tests/src/topic_tests.adb); Visual Studio Code.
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
  * **Lead Engineer:** Full Engineering Team
  * **Description:** Formal live demonstration of the in-process publish-subscribe architecture to project sponsors and faculty advisors.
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
  * **Description:** Define exact binary layout of 14-byte frame header using Ada representation clauses to enforce cross-platform endianness and alignment.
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
  * **Description:** Implement automated test suite verifying representation clause packing, unpacking, and IEEE 802.3 CRC-32 bit-flip rejection.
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
  * **Description:** Build an in-memory loopback transport and a single-process bridge test suite, so bridge behaviour and counters can be checked deterministically without UDP multicast. **Complete (11/30/2026):** [`src/net/beacon-transport-loopback.ads`](../src/net/beacon-transport-loopback.ads) is a generic bounded frame queue of `Depth` frames. `Send` never blocks: a full queue drops the new frame and counts it in `Dropped_Frames`. [`tests/src/bridge_tests.adb`](../tests/src/bridge_tests.adb) runs 36 checks in CI: the loopback itself, egress alone, ingress fed good and malformed frames (exactly 4 rejected frames and 1 sequence gap), a Reliable round trip of 50 messages, and ingress over a fault-injection transport that raises `Socket_Error` on `Receive`. Three bugs seeded in `beacon-bridge.adb` were each caught. The bridge code is unchanged; its fixes are Task 4.4.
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
  * **Description:** Implement and tune UDP multicast socket transport using `GNAT.Sockets`, verifying non-blocking socket options and loopback membership.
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
  * **Description:** Integrate bridge tasks connecting local protected topic queues to UDP transport: Egress (local sub -> wire) and Ingress (wire -> local pub).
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
  * **Description:** Implement two standalone CLI executables demonstrating bidirectional typed message flow across independent OS desktop processes.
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
  * **Description:** Author automated GitHub Actions CI step executing cross-process publisher and subscriber binaries, asserting 0 dropped frames and 0 sequence gaps.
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
  * **Lead Engineer:** Full Engineering Team
  * **Description:** Demo of typed UDP multicast communication between processes, with simulated packet loss detection, delivered as the tagged release `v0.2.0-udp`. No meeting is held to show it.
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
  * **Description:** Design byte-stream point-to-point framing using Consistent Overhead Byte Stuffing (COBS) or SLIP framing for serial UART interfaces.
  * **Resources Required:** COBS/SLIP framing algorithms; serial interface specifications; [`src/net/`](../src/net); Visual Studio Code.
  * **Time Needed:** 22 hours | **Duration:** 1 week in Spring 2027, dated in the end-of-fall re-plan (was Dec 14 – Dec 20, 2026; moved 11/30/2026).
  * **Costs Associated:** \$0.
  * **Predecessors & Successors:**
    * *Predecessors:* Task 4.6, Milestone 3.
    * *Successors:* Task 5.2.

* **Task 5.2: Serial Virtual Port Loopback & Recovery Tests**
  * **Lead Engineer:** Ryan Tomasko (Security & Validation Engineer) & Praise Jibunor (Network Systems Engineer)
  * **Description:** Test serial framing across virtual null-modem serial ports (`socat` / `com0com`), injecting line noise and verifying automatic re-synchronization.
  * **Resources Required:** Virtual serial port emulator (`socat` / `com0com`); noise injection harness.
  * **Time Needed:** 18 hours | **Duration:** 1 week in Spring 2027, dated in the end-of-fall re-plan (was Dec 14 – Dec 20, 2026; moved 11/30/2026).
  * **Costs Associated:** \$0.
  * **Predecessors & Successors:**
    * *Predecessors:* Task 5.1.
    * *Successors:* Spring Semester (Phase 6).

* **Milestone 4: Design Review Presentation 2**
  * **Lead Engineer:** Full Engineering Team
  * **Description:** Deliver Fall Semester Final Review Presentation recapping in-process and network transports to faculty and AdaCore sponsors.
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

**Added 12/08/2026.** These four tasks come from the action items of the 11/20/2026 meeting with Olivier Henley (AdaCore), recorded in [`STAKEHOLDER_MEETING_2026_11_20.md`](STAKEHOLDER_MEETING_2026_11_20.md). The table of policies, delivery modes and publish forms in [`ARCHITECTURE.md`](../ARCHITECTURE.md), written the same day, specifies the behavior they build; the cell numbers below refer to it. The tasks are lettered so they do not clash with the P6.1–P6.5 sections of [`beacon.gantt`](beacon.gantt). Tasks 6.A and 6.B are independent, Task 6.C needs both, and Task 6.D needs all three. Leads, hours and dates are set in the end-of-fall re-plan.

* **Task 6.A: Two-Pass Fan-Out in `Publish`**
  * **Lead Engineer:** Assigned in the end-of-fall re-plan.
  * **Description:** Make `Publish` deliver in two passes: a non-blocking `Try_Push` to every subscriber, then a blocking `Push` only on the Reliable subscribers that were full. Subscribers with room then get each message even when one registered before them is stuck, and each subscriber still sees messages in order because there is one writer (cell 1). Done when a test with a stuck Reliable subscriber registered first shows that the later subscribers still receive every message, the soak test and the Jorvik build still pass, and the "Keep Reliable subscribers first" caveat is removed from `ARCHITECTURE.md` and from the `Publish` comment in `beacon-topic.ads`.
  * **Resources Required:** [`src/beacon-topic.ads`](../src/beacon-topic.ads) and [`src/beacon-topic.adb`](../src/beacon-topic.adb); [`tests/src/topic_tests.adb`](../tests/src/topic_tests.adb) and [`tests/src/topic_soak_tests.adb`](../tests/src/topic_soak_tests.adb); [`jorvik/src/jorvik_check.adb`](../jorvik/src/jorvik_check.adb); Visual Studio Code.
  * **Time Needed:** Estimated in the end-of-fall re-plan | **Duration:** Spring 2027, dated in the end-of-fall re-plan.
  * **Costs Associated:** \$0.
  * **Predecessors & Successors:**
    * *Predecessors:* None.
    * *Successors:* Task 6.C, Task 6.D.
  * **Source:** 11/20/2026 meeting action item "Add two-pass fan-out to `Publish`, then remove the subscriber-order caveat from `ARCHITECTURE.md`."

* **Task 6.B: Per-Subscriber `Skipped` Counter**
  * **Lead Engineer:** Assigned in the end-of-fall re-plan.
  * **Description:** Add `Skipped (S)`, next to `Dropped (S)`: the number of messages a publish form skipped for subscriber `S`, because it was a full Reliable subscriber when `Try_Publish` ran (cell 2) or, after Task 6.C, still full at a `Timed_Publish` deadline (cell 3). Count it inside the protected queue, where `Try_Push` refuses the message, and saturate at `Natural'Last` as `Dropped` does. Today a skip is reported only to the publisher, as `Delivered = False`, with no record of which subscriber missed the message. The counter lets an application's watchdog find the stuck subscriber and lets tests assert on it. `Dropped` stays 0 for Reliable subscribers. Done when tests check exact `Skipped` counts for full and non-full subscribers of both modes, and the Jorvik build passes.
  * **Resources Required:** [`src/beacon-topic.ads`](../src/beacon-topic.ads) and [`src/beacon-topic.adb`](../src/beacon-topic.adb); [`tests/src/topic_tests.adb`](../tests/src/topic_tests.adb); [`jorvik/src/jorvik_check.adb`](../jorvik/src/jorvik_check.adb); Visual Studio Code.
  * **Time Needed:** Estimated in the end-of-fall re-plan | **Duration:** Spring 2027, dated in the end-of-fall re-plan.
  * **Costs Associated:** \$0.
  * **Predecessors & Successors:**
    * *Predecessors:* None.
    * *Successors:* Task 6.C, Task 6.D.
  * **Source:** 11/20/2026 meeting action item "Add a `Skipped` counter per subscriber."

* **Task 6.C: `Timed_Publish` with One Deadline**
  * **Lead Engineer:** Assigned in the end-of-fall re-plan.
  * **Description:** Add `Timed_Publish (P, Msg, Deadline, Delivered)` to `Beacon.Topic.Timed`, next to the timed `Receive`, with `Deadline : Ada.Real_Time.Time`. It is the two-pass fan-out of Task 6.A with the second pass made of timed entry calls on `Push`, all ending at one absolute deadline for the whole fan-out, not a timeout per subscriber. A subscriber still full at the deadline has nothing queued, counts a skip (Task 6.B) and makes `Delivered` False; the others keep the message, as with `Try_Publish` (cells 3 and 6). A deadline already past behaves like `Try_Publish`. Full runtimes only: a timed entry call is a `select`, which Jorvik forbids. The registry walk is in the body of `Beacon.Topic`, so it must become reachable from the child, for example through helpers in the private part. Done when tests cover a deadline met, a deadline missed with one stuck subscriber, and a deadline already past.
  * **Resources Required:** [`src/beacon-topic-timed.ads`](../src/beacon-topic-timed.ads) and [`src/beacon-topic-timed.adb`](../src/beacon-topic-timed.adb); [`src/beacon-topic.ads`](../src/beacon-topic.ads) and [`src/beacon-topic.adb`](../src/beacon-topic.adb); [`tests/src/topic_timed_tests.adb`](../tests/src/topic_timed_tests.adb); Visual Studio Code.
  * **Time Needed:** Estimated in the end-of-fall re-plan | **Duration:** Spring 2027, dated in the end-of-fall re-plan.
  * **Costs Associated:** \$0.
  * **Predecessors & Successors:**
    * *Predecessors:* Task 6.A, Task 6.B.
    * *Successors:* Task 6.D.
  * **Source:** 11/20/2026 meeting action item "Add `Timed_Publish` in `Beacon.Topic.Timed`, with one absolute deadline for the whole fan-out."

* **Task 6.D: Per-Topic Delivery Policy (Partial or All-or-Nothing)**
  * **Lead Engineer:** Assigned in the end-of-fall re-plan.
  * **Description:** Add a delivery policy chosen per topic when it is instantiated: `Partial` (today's behavior, the default) or `All_Or_Nothing`. Olivier Henley recommended this on 11/20: the library provides the mechanisms and the topic picks the policy, as in DDS. Under `All_Or_Nothing` each message is queued to every subscriber or to none, for all three publish forms (cells 7–12). With one writer, a queue that has room keeps it until the writer pushes, so "check every Reliable queue, then push to all" needs no lock across the queues. `Publish` and `Timed_Publish` also need a way to wait for room without pushing, such as an entry whose barrier is `not Full`. The task also decides how a message queued to none shows in `Skipped`. It replaces the deferred requirement FR-08 (a delivery-mode parameter on `Try_Publish`, charter Appendix A) and settles Open Decision 1, so the Week 4 decision comment on `Try_Publish` in `beacon-topic.ads` is updated. Done when tests cover all twelve cells and the Jorvik build passes for `Publish` and `Try_Publish` under both policies.
  * **Resources Required:** [`src/beacon.ads`](../src/beacon.ads); [`src/beacon-topic.ads`](../src/beacon-topic.ads) and [`src/beacon-topic.adb`](../src/beacon-topic.adb); [`src/beacon-topic-timed.adb`](../src/beacon-topic-timed.adb); [`tests/src/`](../tests/src); [`jorvik/src/jorvik_check.adb`](../jorvik/src/jorvik_check.adb); [`ARCHITECTURE.md`](../ARCHITECTURE.md); Visual Studio Code.
  * **Time Needed:** Estimated in the end-of-fall re-plan | **Duration:** Spring 2027, dated in the end-of-fall re-plan.
  * **Costs Associated:** \$0.
  * **Predecessors & Successors:**
    * *Predecessors:* Task 6.A, Task 6.B, Task 6.C.
    * *Successors:* None yet; set in the end-of-fall re-plan.
  * **Source:** 11/20/2026 meeting action item "Settle Open Decision 1 by making partial vs. all-or-nothing a **topic-level** policy."

---

## Complete Traceability & Schedule Matrix

| Phase | Task ID | Task Description | Lead Engineer | Hours | Start Date | End Date | Dependencies |
| :---: | :---: | :--- | :--- | :---: | :---: | :---: | :--- |
| **P1** | **Task 1.1** | Toolchain Setup & Build Verification | Hovan Hodges / Team | 6 | 2026-09-28 | 2026-10-04 | None |
| **P1** | **Task 1.2** | Audit Seed Repository | Hovan Hodges | 20 | 2026-09-28 | 2026-10-11 | Task 1.1 |
| **P1** | **Task 1.3** | Resolve Open Design Decisions | Team (All) | 12 | 2026-10-05 | 2026-10-18 | Task 1.1, Task 1.2 |
| **P2** | **Task 2.1** | Implement Timed Receive in Topic Body | Hovan Hodges | 12 | 2026-10-19 | 2026-10-25 | Task 1.3 |
| **P2** | **Task 2.2** | Timed Receive Unit Tests & Timeout Checks | Praise Jibunor | 12 | 2026-10-19 | 2026-10-25 | Task 1.3, Task 2.1 |
| **P2** | **M1** | **Design Review Presentation 1** | **Team (All)** | **8** | **2026-10-19** | **2026-10-22** | **Task 1.3** |
| **P2** | **Task 2.3** | Harden Protected Queue Entry Barriers | Hovan Hodges | 10 | 2026-10-26 | 2026-11-01 | Task 2.1, M1 |
| **P2** | **Task 2.4** | Multi-Task Blocking-Publish Test | Praise Jibunor | 16 | 2026-10-26 | 2026-11-01 | Task 2.3 |
| **P3** | **Task 3.1** | Verify Best-Effort Drop-Oldest | Hovan Hodges | 12 | 2026-11-02 | 2026-11-08 | Task 2.3, Task 2.4 |
| **P3** | **Task 3.2** | Drop-Oldest Invariant & Property Tests | Ryan Tomasko | 16 | 2026-11-02 | 2026-11-08 | Task 3.1 |
| **P3** | **Task 3.3** | Multi-Task Sustained Soak Stress Test | Ryan Tomasko | 20 | 2026-11-09 | 2026-11-15 | Task 3.2 |
| **P3** | **Task 3.4** | Zero-Heap & Embedded Jorvik Audit | Hovan Hodges | 24 | 2026-11-09 | 2026-11-15 | Task 3.3 |
| **P3** | **Task 3.5** | Expand Flight Telemetry Demo | Praise Jibunor | 20 | 2026-11-16 | 2026-11-22 | Task 3.3, Task 3.4 |
| **P3** | **Task 3.6** | Tag In-Process Release v0.1.0-inproc | Hovan Hodges / Team | 14 | 2026-11-16 | 2026-11-22 | Task 3.5, Task 3.7 |
| **P3** | **Task 3.7** | Subscriber Lifecycle & Registry Lockdown | Hovan Hodges | 12 | 2026-11-16 | 2026-11-22 | Task 3.4 |
| **P3** | **M2** | **In-Process Backend Demo** | **Team (All)** | **4** | **2026-11-16** | **2026-11-22** | **Task 3.5, Task 3.6** |
| **P4** | **Task 4.1** | Wire Header Representation Clauses | Praise Jibunor | 18 | 2026-11-30 | 2026-12-06 | Task 3.6, M2 |
| **P4** | **Task 4.2** | Wire Framing & CRC-32 Unit Tests | Ryan Tomasko | 16 | 2026-11-30 | 2026-12-06 | Task 4.1 |
| **P4** | **Task 4.2b** | In-Memory Loopback Transport & Bridge Tests | Hovan Hodges | 10 | 2026-11-30 | 2026-12-06 | Task 3.7 |
| **P4** | **Task 4.3** | UDP Multicast Transport Tuning | Praise Jibunor | 16 | 2026-12-07 | 2026-12-13 | Task 4.1, Task 4.2 |
| **P4** | **Task 4.4** | Bridge Egress & Ingress Task Integration | Ryan Tomasko | 18 | 2026-12-07 | 2026-12-13 | Task 3.7, Task 4.2b, Task 4.3 |
| **P4** | **Task 4.5** | Cross-Process UDP Publish-Receive | Hovan Hodges | 18 | 2026-12-07 | 2026-12-13 | Task 3.7 |
| **P4** | **Task 4.6** | Headless Cross-Process CI Verification | Hovan Hodges | 16 | 2026-12-14 | 2026-12-20 | Task 4.4, Task 4.5 |
| **P4** | **M3** | **Cross-Process UDP Demo** | **Team (All)** | **6** | **2026-12-14** | **2026-12-20** | **Task 4.5, Task 4.6** |
| **P5** | **Task 5.1** | Serial Transport Architecture & Framing | Praise Jibunor | 22 | Spring 2027 | Spring 2027 | Task 4.6, M3 |
| **P5** | **Task 5.2** | Serial Port Loopback & Recovery Tests | Ryan Tomasko & Praise Jibunor | 18 | Spring 2027 | Spring 2027 | Task 5.1 |
| **P5** | **M4** | **Design Review Presentation 2** | **Team (All)** | **8** | **2026-12-14** | **2026-12-18** | **Task 4.4, Task 4.5** |
| **P6** | **Task 6.A** | Two-Pass Fan-Out in Publish | TBD (re-plan) | TBD | Spring 2027 | Spring 2027 | None |
| **P6** | **Task 6.B** | Per-Subscriber Skipped Counter | TBD (re-plan) | TBD | Spring 2027 | Spring 2027 | None |
| **P6** | **Task 6.C** | Timed_Publish with One Deadline | TBD (re-plan) | TBD | Spring 2027 | Spring 2027 | Task 6.A, Task 6.B |
| **P6** | **Task 6.D** | Per-Topic Delivery Policy | TBD (re-plan) | TBD | Spring 2027 | Spring 2027 | Task 6.A, Task 6.B, Task 6.C |
