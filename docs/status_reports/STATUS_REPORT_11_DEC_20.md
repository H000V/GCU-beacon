# STG-455 Weekly Status Update: Beacon
## Week 15 Status Report: Cross-Process UDP Demo, v0.2.0-udp Release & Design Review Presentation 2

**Course:** STG-455: Capstone Project I — Grand Canyon University  
**Project:** Beacon: Typed Publish-Subscribe Messaging Library in Ada  
**Reporting Period:** Week 15 (Ending December 20, 2026)  
**Overall Project Progress:** **46% Complete**  
**Engineering Team:**  
* Hovan Hodges (Core Systems Engineer)  
* Ryan Tomasko (Security & Validation Engineer)  
* Praise Jibunor (Network Systems Engineer)  
**Mentor:** Steven Faulkner (GCU Mentor) | **Industry Partner:** Olivier Henley (AdaCore GAP)  
**Repository:** [`GCU-beacon`](../..)  

---

## 1. Project Description

Beacon is a typed publish-subscribe messaging library: topics are Ada generic instantiations, so a subscriber to a `Telemetry_Topic` receives `Telemetry_Reading` values directly, never raw bytes to be cast and hoped about. It provides an in-process bounded-queue backend for single-application use and a network backend for cross-process communication on desktop.

---

## 2. Project Status Summary

**Percent Complete: 46%**  
Week 15 (Dec 14 – Dec 20) closed Phase 4, Phase 5 and the Fall 2026 semester. Every task and milestone scheduled for the fall is complete, except the serial transport (Tasks 5.1 and 5.2), which moved to Spring 2027 on 11/30.

The three tasks that were in progress in the Week 14 report are finished: **Task 4.3 (GNAT.Sockets UDP Multicast Transport Tuning)** on 12/13, **Task 4.4 (Bridge Egress & Ingress Task Integration)** on 12/15 and **Task 4.5 (Cross-Process UDP Publish-Receive)** on 12/16. **Task 4.6 (Headless Cross-Process CI Verification Test)** followed on 12/16, four days early. Two separate programs now exchange typed messages in both directions over UDP multicast. CI runs both programs on every push, on Ubuntu and Windows, and fails if one reading is lost.

**Milestone 3 (Cross-Process UDP Demo)** was delivered on 12/16 as the tagged release [`v0.2.0-udp`](https://github.com/H000V/GCU-beacon/releases/tag/v0.2.0-udp), four days before its 12/20 date. The same day, the patch release [`v0.2.1-udp`](https://github.com/H000V/GCU-beacon/releases/tag/v0.2.1-udp) fixed a queue in the demo that was too small on Windows. **Milestone 4 (Design Review Presentation 2)** was delivered on 12/18.

Winter break follows (Dec 20 – Jan 03). The work planned in Section 6 is for January 11 – January 17, 2027 (Week 17), in the first spring block, Distributed Demo & Hardening, which ends with Milestone 5 on Jan 31.

---

## 3. Timeline Snapshot

The timeline snapshot below illustrates the engineering schedule for Project Beacon, translating AdaCore's overarching 32-week lifecycle roadmap into the team's 15-week Fall 2026 execution matrix across five sequential phases.

![Figure 1. GANTT Chart of Tasks for Fall 2026 Semester](../assets/beacon_gantt_chart_fall2026.png)  
*Figure 1. GANTT Chart of Tasks for Fall 2026 Semester.*

Figure 1 exhibits the chronological progression of tasks, dependencies, and critical milestone gates structured across five distinct engineering phases:
* **Phase 1: Environment Setup & Design Decisions (Weeks 1–6, Sep 07 – Oct 18):** Focuses on onboarding, GNAT 2022 toolchain verification with Alire, auditing the Ada seed repository, and resolving open architectural decisions (e.g., timed receive semantics, static subscriber registry lockdown) in consultation with AdaCore and GCU mentors.
* **Phase 2: Timed Receive, Concurrency Hardening & Design Review 1 (Weeks 7–8, Oct 19 – Nov 01):** Focuses on core subscriber synchronization. Major deliverables include delivering Milestone 1 (Design Review Presentation 1), implementing timed `Receive` (which blocks until a message arrives or an `Ada.Real_Time.Time_Span` timeout expires), and hardening protected entry barriers under the Ceiling Priority Protocol (CPP).
* **Phase 3: In-Process Soak & Demo Release (Weeks 9–11, Nov 02 – Nov 22):** Completed. It validated the in-process core: formally proving ring buffer pointer arithmetic (Task 3.1), property-based invariant testing (Task 3.2), multi-task sustained soak stress testing at 1 kHz (Task 3.3), zero-heap Jorvik profile auditing (Task 3.4), the flight telemetry demo (Task 3.5), subscriber lifecycle and registry lockdown (Task 3.7), and the `v0.1.0-inproc` release (Task 3.6). It closed with **Milestone 2: In-Process Backend Demo** on 11/20.
* **Thanksgiving Break (Week 12, Nov 23 – Nov 29):** No scheduled work. Phase 4 moved one week later on 11/30.
* **Phase 4: Wire Protocol & UDP Prototype (Weeks 13–15, Nov 30 – Dec 20):** Completed. It moved Beacon to communication between processes: aligning the 14-byte wire frame header defined with Ada representation clauses (Task 4.1), testing framing and IEEE 802.3 CRC-32 integrity checks (Task 4.2), an in-memory loopback transport for bridge tests (Task 4.2b), tuning the UDP multicast transport (Task 4.3), integrating the Ingress/Egress bridge tasks (Task 4.4), and the cross-process demo and CI test (Tasks 4.5 and 4.6). It closed with **Milestone 3: Cross-Process UDP Demo**, delivered as the tagged release `v0.2.0-udp` on 12/16.
* **Phase 5: Design Review 2 & Fall Finish (Week 15, Dec 14 – Dec 18):** Completed. It delivered **Milestone 4: Design Review Presentation 2** on 12/18. The serial transport tasks (COBS stream framing over virtual ports, Tasks 5.1 and 5.2) moved to Spring 2027.
* **Winter Break (Dec 20 – Jan 03):** No scheduled work.
* **Phase 6: Spring 2027 (Weeks 16–28, Jan 04 – Apr 12):** Begins with Distributed Demo & Hardening (Weeks 16–19), which runs Beacon on separate devices over UDP and a serial link and ends with **Milestone 5: Full Distributed System Signoff** on Jan 31.

The team closed the fall at the end of **Week 15, the last week of Phases 4 and 5**. Figure 1 predates the 11/6, 11/30 and 12/08 schedule updates: it does not show Task 3.7, Task 4.2b, the Thanksgiving break, Phase 4's move one week later, or Task 4.5's move to Week 14.

---

## 4. Current Concept

![Figure 2. Current Design/Architecture Concept](../assets/beacon_architecture_layers.png)  
*Figure 2. Current Design/Architecture Concept.*

Project Beacon is a typed publish-subscribe messaging library implemented in Ada 2022, engineered for safety-critical, hard real-time, and embedded aerospace applications. Figure 2 illustrates the layered system architecture, governed by the following core technical principles:

1. **Strict Downward Layering & Dependency Inversion:** Dependencies flow exclusively downward. The core messaging packages contain zero references to network sockets, heap allocators, or byte-level serialization. Network and bridge components act merely as external clients to the topic layer, ensuring that in-process embedded applications remain completely decoupled from network overhead.
2. **Decoupling Data Structures from Concurrency (SPARK Verification Boundary):**  
   * **`Beacon.Queue` (Generic Ring Buffer):** A pure, deterministic FIFO ring buffer implemented without tasking, entry barriers, or dynamic memory allocations. Because it operates solely on index arithmetic over a fixed array, it serves as the formal SPARK verification target for circular invariants.
   * **`Beacon.Topic` (Protected Concurrency Wrapper):** Wraps `Beacon.Queue` within an Ada `protected type Bounded_Queue`. It enforces task synchronization, ceiling priority locking (`Ceiling_Locking`), and barrier evaluation (`Reliable` vs. `Best_Effort`) while maintaining thread safety without muddying the mathematical proof of the underlying queue.
3. **Strongly Typed Generics vs. Untyped Casting:** Unlike traditional C/POSIX message brokers that exchange untyped `void*` buffers, Beacon instantiates topics as Ada generic packages parameterized by a concrete `Message_Type` (e.g., `Telemetry_Reading`). Publishers and subscribers exchange strongly typed Ada records directly, eliminating runtime type casting and serialization overhead in single-process deployments.
4. **Dual Quality of Service (QoS) Delivery Modes:** Each subscriber declares a delivery mode at instantiation:
   * **`Reliable` Mode:** Guarantees zero dropped messages. If a subscriber's queue fills to `Queue_Depth`, publishing tasks block at the entry barrier until room is freed, or `Try_Publish` reports `Delivered = False`.
   * **`Best_Effort` Mode:** Prioritizes telemetry freshness over completeness. If the queue is saturated, incoming messages overwrite the oldest unread element, and an internal saturation-bounded counter tracks drops without blocking publishers.
5. **Static Subscriber Registry with Lockdown:** Subscribers register at startup, before any message flows. The first `Publish` or `Try_Publish` locks the registry for the rest of the program (`Is_Locked`), after which `Create_Subscriber` and `Delete_Subscriber` fail their preconditions. The registry is therefore static while messages flow and never holds a dangling access value. These preconditions are checked in every build.
6. **Decoupled Desktop Network Transport (`Beacon.Bridge` & `Beacon.Wire`):** For multi-process communication on desktop platforms, `Beacon.Bridge` spawns independent Ingress and Egress tasks. Egress drains messages from a local subscriber, packages them into wire frames (a fixed 14-byte header governed by an Ada record representation clause with `Alignment => 1`, so it can be read at any byte offset, followed by the payload, with a CRC-32 checksum over both), and transmits them via UDP multicast (`GNAT.Sockets`). Ingress validates wire frames and injects them into local topics via `Try_Publish`, isolating in-process publishers from remote network latency. The bridge reaches the network only through the `Beacon.Transport` interface, so an in-memory loopback transport can stand in for UDP in tests, and `Beacon.Transport.Lossy` can wrap either one and lose frames on purpose. UDP does not resend a lost frame, so the bridge counts losses instead: `Egress_Drops` before the wire, `Sequence_Gaps` on the wire, and `Ingress_Drops` after it.
7. **Policies, Delivery Modes and Publish Forms:** What happens to a message depends on three choices: a delivery policy set per topic (Partial or All-or-nothing), a delivery mode set per subscriber (`Reliable` or `Best_Effort`), and a publish form chosen per call (`Publish`, `Try_Publish` or `Timed_Publish`). [`ARCHITECTURE.md`](../../ARCHITECTURE.md) defines all twelve combinations. Beacon implements the Partial policy with `Publish` and `Try_Publish` today; `Timed_Publish` (Task 6.C) and All-or-nothing delivery (Task 6.D) follow in Spring 2027, with the table as their specification.

---

## 5. Accomplishments and Learning

* **Hovan Hodges:**
  * Cross-Process UDP Publish-Receive, Task 4.5 (Accomplished, 12/16)
    * Built the two-process demo. [`net_publisher`](../../demo/src/net_publisher.adb) sends temperature readings at 1 kHz, and [`net_subscriber`](../../demo/src/net_subscriber.adb) sends `Start` and `Stop` commands back on a second topic, so either program can be started first. Each program checks its own run and reports the result in its exit status.
    * Added `Beacon.Transport.Lossy`, which loses every Nth frame on purpose to show that loss is detected, and the `Egress_Drops` counter, which shows messages dropped before they reach the network.
    * Learned that a sequence gap counter does not see every loss. With no publisher at all, the old demo reported 0 gaps and passed. The subscriber now also compares the total with the number it expects.
  * Headless Cross-Process CI Verification Test, Task 4.6 (Accomplished, 12/16)
    * Wrote [`cross_process_test.sh`](../../demo/cross_process_test.sh), which runs the two programs as separate processes in five cases. Two of them must fail, to prove that the test can fail. CI runs it on Ubuntu and in a new Windows job. Nine bugs planted one at a time were all caught by this test or the unit tests.
  * Tag Releases `v0.2.0-udp` and `v0.2.1-udp`, Milestone 3 (Accomplished, 12/16)
    * Published both as GitHub pre-releases, each tagged only after the full CI workflow passed on that commit, then moved the crates to `0.3.0-dev`.
    * After the first release, the demo failed 20 of 65 clean runs on a Windows laptop. One multicast send can stall there, and the publisher's queue of 32 readings overflowed. With a queue of 128, the demo passed 65 of 65 runs, and `v0.2.1-udp` ships that fix. The lesson: the 210 clean runs before the release did not prove that the queue was large enough.
* **Praise Jibunor:**
  * GNAT.Sockets UDP Multicast Transport Tuning, Task 4.3 (Accomplished, 12/13)
    * Fixed the four 11/06 code review findings in [`beacon-transport-udp.adb`](../../src/net/beacon-transport-udp.adb): `Receive` reuses one selector instead of creating one per call, `Open` no longer leaks the socket when it fails, a Windows "connection reset" is counted in `Receive_Errors` instead of raised, and `Send` and `Receive` no longer copy the frame.
    * Fixed "Address already in use" on macOS, where a second process could not open the same group and port. The demo then received 200 of 200 readings there in three runs.
  * Review the Repository (Accomplished)
  * Assist with Design Review Presentation 2 (Accomplished, 12/18)
* **Ryan Tomasko:**
  * Bridge Egress & Ingress Task Integration, Task 4.4 (Accomplished, 12/15)
    * Fixed the remaining 11/06 code review findings in [`beacon-bridge.adb`](../../src/net/beacon-bridge.adb). `Publish` is safe after `Stop`, a failure in the transport or a codec costs one message instead of ending the task, a second start is refused, the counters saturate, and egress waits for a message instead of polling every 1 ms. The new `Shutdown` ends the egress task.
    * Extended `bridge_tests` to 61 checks, which passed 50 of 50 repeat runs and caught 10 of 12 planted bugs. The other two change nothing a caller can see. Details are in [`TASK_4_4_VERIFICATION_REPORT.md`](../TASK_4_4_VERIFICATION_REPORT.md).
  * Review the Repository (Accomplished)
  * Assist with Design Review Presentation 2 (Accomplished, 12/18)
* **Team:**
  * Deliver Design Review Presentation 2, Milestone 4 (Accomplished, 12/18)
    * Compared Beacon's static topics with a dynamic message broker and recommended static topics as the final design. They meet nine of the ten functional requirements. The tenth, a delivery policy per topic (FR-08), is designed and planned for spring.

---

## 6. Work Planned for January 11 – January 17, 2027 (Week 17)

* **Hovan Hodges:**
  * Telemetry & Ground Station Live Dashboard
    * Build a ground station program that subscribes to the telemetry topics over UDP and shows the latest values live.
* **Praise Jibunor:**
  * Serial Transport Architecture & Stream Framing (Task 5.1)
    * Design how a frame is marked on a serial byte stream, which has no packet boundaries as UDP does. COBS framing is the planned method. The result is a second network implementation of the `Beacon.Transport` interface, and Task 5.2 tests it.
* **Ryan Tomasko:**
  * Cross-Process Sequence Gap & Loss Display
    * Show the bridge's loss counters (`Egress_Drops`, `Sequence_Gaps` and `Ingress_Drops`) for each topic on the ground station, and check them against known losses made with `Beacon.Transport.Lossy`.
* **Team:**
  * Finish the Spring 2027 Re-Plan
    * Set dates, leads and hours in the [Work Breakdown Structure](../WORK_BREAKDOWN_STRUCTURE.md) and the Gantt chart for Task 5.2 and Tasks 6.A to 6.D, and remove the February proof tasks that were already finished in Week 9.
    * Re-date the two tasks that the Gantt chart puts in Week 16 (Jan 04 – Jan 10) and that this week's work builds on: multi-publisher sequence gap tracking and the setup of sensor nodes 1 and 2.

---

## 7. Risks

### Risk Management Matrix

| Risk ID | Category | Risk Description | Initial Logged | Current Status | Impact / Probability | Mitigation Strategy & Ownership |
| :---: | :---: | :--- | :---: | :---: | :---: | :--- |
| **R-01** | Technical | Ada 2022 & SPARK Proof Learning Curve delaying verification tasks. | Week 4 (1%) | **Monitored** | Medium / Low | Reference Ada 2022 Reference Manual and GAP guidelines; incremental proof strategy separating pure queue logic from tasking. *(Lead: Hovan Hodges)* |
| **R-02** | Technical | Risk of inadvertent dynamic memory allocations or secondary stack usage violating the Ada Jorvik profile. | Week 6 (5%) | **Mitigated** | Medium / Low | Task 3.4 (completed 11/12) made the entry barriers read Boolean components and moved the timed `Receive` to `Beacon.Topic.Timed`. The core now builds and runs under `pragma Profile (Jorvik)` with no-heap and no-secondary-stack restrictions, and CI runs this check. Not yet run on an embedded runtime. *(Lead: Hovan Hodges)* |
| **R-03** | Organizational | Loss of a team member in Week 7 potentially impacting validation cadence and documentation. | Week 7 (7%) | **Resolved** | Medium / Low | Work breakdown structure successfully consolidated; Ryan Tomasko assumed Security & Validation responsibilities, and Praise Jibunor absorbed bridge verification. Velocity is stabilized. *(Full Team)* |
| **R-04** | Technical | Risk of deadlock, starvation, or priority inversions under high-concurrency multi-task publishing. | Week 8 (10%) | **Mitigated** | High / Low | Enforced Ceiling Priority Protocol (`Ceiling_Locking`, `Priority_Queuing`) in `gnat.adc` and bound `Ceiling_Priority` aspect to protected queues. Blocking behavior under contention is covered by the Task 2.4 multi-task test and the Task 3.3 soak, whose watchdog fails the run on deadlock. The Task 4.2b bridge tests add a watchdog that fails the run if a bridge task hangs. *(Lead: Praise Jibunor)* |
| **R-05** | Technical | Sustained 1 kHz multi-task load exposing thread scheduling anomalies, CPU starvation, or violations of the `Dropped(Reliable) = 0` invariant. | Week 9 (13%) | **Mitigated** | High / Low | Task 3.3 (completed 11/15) holds `Dropped(Reliable) = 0` with in-order, exactly-once Reliable delivery under a 1 kHz soak and concurrent floods, in CI on every push. Latency is measured, not gated; on Windows the 16 ms timer tick dominates desktop timing, so timing figures come from the Linux CI log. *(Lead: Ryan Tomasko)* |
| **R-06** | Schedule | Code review follow-up work (Task 3.7 added, Task 3.4 re-baselined from 16 to 24 hours) compressing the Week 11 schedule ahead of Milestone 2. | Week 10 (16%) | **Resolved** | Medium / Low | Tasks 3.5 and 3.7 were completed on 11/16 and Task 3.6 on 11/18, ahead of the 11/22 plan; Milestone 2 was delivered on 11/20. *(Full Team)* |
| **R-07** | Schedule | Week 12 (Nov 23 – Nov 29) falls over Thanksgiving and holds three Phase 4 tasks (4.1, 4.2 and 4.2b), two of which list Task 4.1 as a predecessor. | Week 11 (28%) | **Resolved** | Medium / Low | Week 12 became a break with no scheduled work, and on 11/30 Phase 4 moved one week later. Task 4.2b's predecessor changed from Task 4.1 to Task 3.7, so it did not wait on Task 4.1. All three tasks finished by 12/02. *(Full Team)* |
| **R-08** | Schedule | After the Thanksgiving re-plan, Tasks 4.3 through 4.6 form a chain across Weeks 14 and 15, Milestone 3 falls on 12/20, the last day of the fall schedule, and Design Review 2 (12/18) comes before the UDP demo is finished. | Week 13 (35%) | **Resolved** | High / Medium | Moving Task 4.5 off the chain on 12/08 worked. Tasks 4.4 and 4.5 finished two and three days late, but Task 4.6 and the `v0.2.0-udp` release closed on 12/16, four days early and before Design Review 2. *(Full Team)* |
| **R-09** | Technical | Tasks 4.4 and 4.5 run in the same week and touch the same interface: Task 4.4 moves the egress `Mode` from `Start_Egress` to a generic formal of `Beacon.Bridge`, and the Task 4.5 demos call it. | Week 14 (38%) | **Resolved** | Medium / Medium | Task 4.4 landed first, on 12/15, and the Task 4.5 demos were written against the new interface on 12/16. CI stayed green on `main`. *(Leads: Ryan Tomasko, Hovan Hodges)* |
| **R-10** | Technical | The UDP link has only run between two programs on one computer. Loss and delay between separate devices are unknown. | Week 15 (46%) | **Active** | Medium / Medium | The spring distributed demo runs on separate devices by Jan 31 (Milestone 5), and two Raspberry Pi boards are in the budget. The bridge counts losses at each stage, so a lossy link is visible. *(Full Team)* |
| **R-11** | Schedule | Tasks 5.1, 5.2 and 6.A to 6.D came from the fall and have no dates in the WBS yet, while the spring schedule is already full up to the Mar 14 feature freeze. | Week 15 (46%) | **Active** | Medium / Medium | Finish the spring re-plan in the week of Jan 11. The SPARK proof of `Beacon.Queue`, planned for February, was finished in Week 9, which frees about three weeks for this work. *(Full Team)* |

### Updates for Active Risks
* **Risk R-10 (Active, New):** Every two-process result so far comes from one machine at a time: Linux and Windows in CI, a Windows laptop, and an earlier version of the demo on macOS. The Windows queue problem fixed in `v0.2.1-udp` showed that timing on one machine can change within a day, so results between devices will need repeated runs.
* **Risk R-11 (Active, New):** Design Review Presentation 2 gave the spring timeline: the serial link in January, and `Timed_Publish` and the delivery policy from February 1 to March 14. The WBS and the Gantt chart do not show it yet.

---

## 8. Deliverables and Milestones

### Milestones
| Milestone | Planned | Forecasted | Actual | Status |
| :--- | :---: | :---: | :---: | :--- |
| Initial Research & Design | 10/04 | 10/04 | 10/04 | **Completed** |
| First meeting with AdaCore contact | 10/14 | 10/14 | 10/14 | **Completed** |
| Design Review Presentation Meeting | 10/22 | 10/22 | 10/22 | **Completed** |
| In-Process Backend Demo | 11/22 | 11/20 | 11/20 | **Completed** |
| Cross-Process UDP Demo (`v0.2.0-udp` Release) | 12/13 | 12/20 | 12/16 | **Completed** |
| Design Review Presentation 2 | 12/18 | 12/18 | 12/18 | **Completed** |

### Deliverables
| Deliverable | Planned | Forecasted | Actual | Status |
| :--- | :---: | :---: | :---: | :--- |
| Team Members Specific Roles & Responsibilities | 10/08 | 10/08 | 10/08 | **Completed** |
| Research Industry Standards | 10/11 | 10/11 | 10/11 | **Completed** |
| Gather Stakeholder Feedback | 10/15 | 10/15 | 10/15 | **Completed** |
| Create Bill of Materials (BOM) for Software and Cloud-Based Projects | 10/18 | 10/18 | 10/18 | **Completed** |
| Finalize Product Functional Requirements | 10/18 | 10/18 | 10/18 | **Completed** |
| Finalize Project Timeline and Work Breakdown Structure | 10/18 | 10/18 | 10/18 | **Completed** |
| Implement Timed Receive in Topic Body | 10/25 | 10/25 | 10/28 | **Completed** |
| Implement Timed Receive Unit Tests & Timeout Checks | 10/25 | 11/01 | 10/29 | **Completed** |
| Implement Hardened Protected Queue Entry Barriers | 11/01 | 11/01 | 11/02 | **Completed** |
| Complete Project Portfolio | 11/01 | 11/01 | 11/01 | **Completed** |
| Implement Multi-Task Blocking-Publish Test | 11/01 | 11/08 | 11/12 | **Completed** |
| Verify Best-Effort Drop-Oldest | 11/08 | 11/08 | 11/04 | **Completed** |
| Drop-Oldest Invariant & Property Tests | 11/08 | 11/08 | 11/07 | **Completed** |
| Compile October Expense Report | 11/08 | 11/08 | 11/07 | **Completed** |
| Multi-Task Sustained Soak Stress Test | 11/15 | 11/15 | 11/15 | **Completed** |
| Zero-Heap & Embedded Jorvik Audit | 11/15 | 11/15 | 11/12 | **Completed** |
| Expand Flight Telemetry Demo | 11/22 | 11/15 | 11/16 | **Completed** |
| Subscriber Lifecycle & Registry Lockdown | 11/22 | 11/22 | 11/16 | **Completed** |
| Tag In-Process Release v0.1.0-inproc | 11/22 | 11/22 | 11/18 | **Completed** |
| Updated Stakeholder Feedback | 11/22 | 11/20 | 11/22 | **Completed** |
| Wire Header Representation Clauses Layout | 11/29 | 12/06 | 12/01 | **Completed** |
| Wire Framing & CRC-32 Unit Test Suite | 11/29 | 12/06 | 12/02 | **Completed** |
| In-Memory Loopback Transport & Bridge Tests | 11/29 | 12/06 | 11/30 | **Completed** |
| Policy, Delivery Mode & Publish Form Table | 12/13 | 12/08 | 12/08 | **Completed** |
| GNAT.Sockets UDP Multicast Transport Tuning | 12/06 | 12/13 | 12/13 | **Completed** |
| Bridge Egress & Ingress Task Integration | 12/06 | 12/13 | 12/15 | **Completed** |
| Implement Cross-Process UDP Publish-Receive | 12/13 | 12/13 | 12/16 | **Completed** |
| Headless Cross-Process CI Verification Test | 12/13 | 12/20 | 12/16 | **Completed** |

---

## 9. Attachments

* GitHub pre-release `v0.2.0-udp` (Milestone 3): [https://github.com/H000V/GCU-beacon/releases/tag/v0.2.0-udp](https://github.com/H000V/GCU-beacon/releases/tag/v0.2.0-udp)
* GitHub pre-release `v0.2.1-udp` (demo fix): [https://github.com/H000V/GCU-beacon/releases/tag/v0.2.1-udp](https://github.com/H000V/GCU-beacon/releases/tag/v0.2.1-udp)
* CI run for `v0.2.1-udp`, Ubuntu and Windows: [https://github.com/H000V/GCU-beacon/actions/runs/49968853097](https://github.com/H000V/GCU-beacon/actions/runs/49968853097)
* Task 4.4 verification report: [https://github.com/H000V/GCU-beacon/blob/main/docs/TASK_4_4_VERIFICATION_REPORT.md](https://github.com/H000V/GCU-beacon/blob/main/docs/TASK_4_4_VERIFICATION_REPORT.md)
* Task 4.5 verification report: [https://github.com/H000V/GCU-beacon/blob/main/docs/TASK_4_5_VERIFICATION_REPORT.md](https://github.com/H000V/GCU-beacon/blob/main/docs/TASK_4_5_VERIFICATION_REPORT.md)
* Task 4.6 verification report: [https://github.com/H000V/GCU-beacon/blob/main/docs/TASK_4_6_VERIFICATION_REPORT.md](https://github.com/H000V/GCU-beacon/blob/main/docs/TASK_4_6_VERIFICATION_REPORT.md)

---

## 10. Approvals

| Team Role | Print Name | Signature | Date |
| :--- | :--- | :---: | :---: |
| **Mentor** | Steven Faulkner | | |
| **Core Engineer** | Hovan Hodges | | |
| **Security Engineer** | Ryan Tomasko | | |
| **Network Engineer** | Praise Jibunor | | |
