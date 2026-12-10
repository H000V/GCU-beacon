# STG-455 Weekly Status Update: Beacon
## Week 14 Status Report: Task 4.5 Moved Forward, Milestone 3 as a Tagged Release, Policy Table, and UDP Transport, Bridge & Cross-Process Demo Work

**Course:** STG-455: Capstone Project I — Grand Canyon University  
**Project:** Beacon: Typed Publish-Subscribe Messaging Library in Ada  
**Reporting Period:** Week 14 (Ending December 13, 2026; status as of December 9, 2026)  
**Overall Project Progress:** **38% Complete**  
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

**Percent Complete: 38%**  
Week 14 (Dec 07 – Dec 13) is the second working week of Phase 4. On 12/08 the team changed the plan for the rest of the fall ([`PROJECT_CHARTER.md`](../PROJECT_CHARTER.md) v1.13 to v1.15). **Task 4.5 (Cross-Process UDP Publish-Receive)** moved one week earlier, from Week 15 to Week 14, so it runs alongside Tasks 4.3 and 4.4. Its predecessor is now Task 3.7 instead of Task 4.4: the demos build on the bridge and UDP transport as they are now, which register safely since Task 3.7, so they do not wait for the Task 4.3 and 4.4 fixes. Task 4.6 now follows both Task 4.4 and Task 4.5 and moved from Ryan Tomasko to Hovan Hodges. **Milestone 3 (Cross-Process UDP Demo)** no longer has a demo meeting: the two-process demo ships in the tagged release `v0.2.0-udp` on 12/20, which is created only after the full CI workflow, including the Task 4.6 cross-process step, passes. Milestone 4 now also follows Task 4.5, so Design Review 2 on 12/18 can show the finished two-process demo. The same day, the team closed two action items from the 11/20 meeting with Olivier Henley in [`ARCHITECTURE.md`](../../ARCHITECTURE.md): a table of the two delivery policies (Partial and All-or-nothing), two delivery modes and three publish forms that defines all twelve combinations, and a section on stuck subscribers that gives the Jorvik watchdog pattern and explains why the library has no watchdog. The other four action items became Spring 2027 Tasks 6.A to 6.D in the [Work Breakdown Structure](../WORK_BREAKDOWN_STRUCTURE.md): a two-pass fan-out in `Publish`, a per-subscriber `Skipped` counter, `Timed_Publish` with one deadline for the whole fan-out, and a per-topic delivery policy, which replaces the deferred requirement FR-08. They will be dated in the end-of-fall re-plan. All three Week 14 tasks are in progress and are planned to be completed on 12/13, the last day of Week 14, after this report is submitted: **Task 4.3 (GNAT.Sockets UDP Multicast Transport Tuning)**, **Task 4.4 (Bridge Egress & Ingress Task Integration)** and **Task 4.5 (Cross-Process UDP Publish-Receive)**. Week 15 holds Task 4.6, Design Review 2 on 12/18 and the `v0.2.0-udp` release on 12/20.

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
* **Phase 4: Wire Protocol & UDP Prototype (Weeks 13–15, Nov 30 – Dec 20):** The current operating phase. It moves Beacon to communication between processes: aligning the 14-byte wire frame header defined with Ada representation clauses (Task 4.1), testing framing and IEEE 802.3 CRC-32 integrity checks (Task 4.2), an in-memory loopback transport for bridge tests (Task 4.2b), tuning the UDP multicast transport (Task 4.3), integrating the Ingress/Egress bridge tasks (Task 4.4), and the cross-process demo and CI test (Tasks 4.5 and 4.6). Task 4.5 moved from Week 15 to Week 14 on 12/08. The phase ends with **Milestone 3: Cross-Process UDP Demo**, delivered as the tagged release `v0.2.0-udp` on 12/20.
* **Phase 5: Design Review 2 & Fall Finish (Week 15, Dec 14 – Dec 18):** Delivers **Milestone 4: Design Review Presentation 2** on 12/18, which presents the finished two-process demo (Task 4.5) and the Task 4.6 CI work as it stands that day. The serial transport tasks (COBS stream framing over virtual ports, Tasks 5.1 and 5.2) moved to Spring 2027.

The team is currently operating in **Week 14, the second working week of Phase 4**. Tasks 4.3, 4.4 and 4.5 are in progress and planned for completion on 12/13. Spring 2027 Tasks 6.A to 6.D, added on 12/08, will be dated with Tasks 5.1 and 5.2 in the end-of-fall re-plan. Figure 1 predates the 11/6, 11/30 and 12/08 schedule updates: it does not show Task 3.7, Task 4.2b, the Thanksgiving break, Phase 4's move one week later, or Task 4.5's move to Week 14.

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
6. **Decoupled Desktop Network Transport (`Beacon.Bridge` & `Beacon.Wire`):** For multi-process communication on desktop platforms, `Beacon.Bridge` spawns independent Ingress and Egress tasks. Egress drains messages from a local subscriber, packages them into wire frames (a fixed 14-byte header governed by an Ada record representation clause with `Alignment => 1`, so it can be read at any byte offset, followed by the payload, with a CRC-32 checksum over both), and transmits them via UDP multicast (`GNAT.Sockets`). Ingress validates wire frames and injects them into local topics via `Try_Publish`, isolating in-process publishers from remote network latency. The bridge reaches the network only through the `Beacon.Transport` interface, so an in-memory loopback transport can stand in for UDP in tests.
7. **Policies, Delivery Modes and Publish Forms:** What happens to a message depends on three choices: a delivery policy set per topic (Partial or All-or-nothing), a delivery mode set per subscriber (`Reliable` or `Best_Effort`), and a publish form chosen per call (`Publish`, `Try_Publish` or `Timed_Publish`). [`ARCHITECTURE.md`](../../ARCHITECTURE.md) defines all twelve combinations. Beacon implements the Partial policy with `Publish` and `Try_Publish` today; `Timed_Publish` (Task 6.C) and All-or-nothing delivery (Task 6.D) follow in Spring 2027, with the table as their specification.

---

## 5. Accomplishments and Learning

* **Hovan Hodges:**
  * Cross-Process UDP Publish-Receive, Task 4.5 (In Progress, planned completion 12/13)
    * Builds the two-process demo on [`demo/src/net_publisher.adb`](../../demo/src/net_publisher.adb) and [`demo/src/net_subscriber.adb`](../../demo/src/net_subscriber.adb), which send typed telemetry readings from one OS process to another over UDP multicast. The task moved into Week 14 on 12/08 and builds on the bridge and UDP transport as they are now. Task 4.4 changes the bridge interface this week (the egress `Mode` becomes a generic formal of `Beacon.Bridge`), so whichever of the two tasks lands second updates the demo calls in the same change, and CI stays green.
  * Re-Plan Week 14 and Milestone 3 (Accomplished, 12/08)
    * Moved Task 4.5 to Week 14, made Task 4.6 follow Tasks 4.4 and 4.5, and changed Milestone 3 to the `v0.2.0-udp` tagged release in the WBS, the Gantt files, the schedule matrix and the charter (v1.13 to v1.15).
    * Added Spring 2027 Tasks 6.A to 6.D to the WBS from the 11/20 meeting action items, and updated the charter's deferred FR-08 requirement to point to Task 6.D.
* **Praise Jibunor:**
  * GNAT.Sockets UDP Multicast Transport Tuning, Task 4.3 (In Progress, planned completion 12/13)
    * Tunes the UDP multicast transport in [`src/net/beacon-transport-udp.adb`](../../src/net/beacon-transport-udp.adb) and fixes the four 11/06 code review findings: `Receive` creates a new selector on every call, `Open` leaks the socket when a socket option fails, `Receive` can raise `Socket_Error` on Windows after an earlier send was refused, and `Send` copies each frame twice.
* **Ryan Tomasko:**
  * Bridge Egress & Ingress Task Integration, Task 4.4 (In Progress, planned completion 12/13)
    * Fixes the 11/06 code review findings in [`src/net/beacon-bridge.adb`](../../src/net/beacon-bridge.adb): the egress subscriber moves to library level so the registry never points at freed memory after `Stop`, both bridge tasks get exception handlers that record failures, ingress counts the messages it could not deliver, a second `Start_Egress` or `Start_Ingress` is refused, the counters saturate, and egress waits on the timed `Receive` instead of polling every 1 ms. Each fix is tested over the Task 4.2b loopback transport with `bridge_tests`.
* **Team:**
  * Write the Policy, Delivery Mode & Publish Form Table (Accomplished, 12/08)
    * Added a table to [`ARCHITECTURE.md`](../../ARCHITECTURE.md) of the two delivery policies, two delivery modes and three publish forms, with the meaning of all twelve combinations. It is the Spring 2027 specification for `Timed_Publish` and All-or-nothing delivery.
    * Added a section on stuck subscribers and watchdogs: a publisher that must not stall uses `Try_Publish` (or, later, `Timed_Publish`) instead of `Publish`, and under Jorvik a periodic task counts consecutive `Try_Publish` failures. Beacon itself has no watchdog, because it could not free a stuck publisher without breaking the `Dropped = 0` guarantee for Reliable subscribers.
    * Checked off both action items in [`STAKEHOLDER_MEETING_2026_11_20.md`](../STAKEHOLDER_MEETING_2026_11_20.md), and linked the other four to Tasks 6.A to 6.D.

---

## 6. Work Planned for Next Week

* **Hovan Hodges:**
  * Headless Cross-Process CI Verification Test (Task 4.6)
    * Replace the CI UDP step's check for `done, 200 readings` with assertions on the bridge counters (`Sequence_Gaps`, rejected frames and the ingress-drop counter added in Task 4.4).
  * Tag Release `v0.2.0-udp` (Milestone 3, 12/20)
    * Set the three crate versions to `0.2.0-udp`, tag the release only after the full CI workflow passes on that commit, publish it as a GitHub pre-release with notes from [`CHANGELOG.md`](../../CHANGELOG.md), then move the crates to `0.3.0-dev`.
* **Praise Jibunor:**
  * Review the Repository
  * Assist with Design Review Presentation 2 (Milestone 4, 12/18)
* **Ryan Tomasko:**
  * Review the Repository
  * Assist with Design Review Presentation 2 (Milestone 4, 12/18)
* **Team:**
  * Deliver Design Review Presentation 2 (Milestone 4, 12/18)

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
| **R-08** | Schedule | After the Thanksgiving re-plan, Tasks 4.3 through 4.6 form a chain across Weeks 14 and 15, Milestone 3 falls on 12/20, the last day of the fall schedule, and Design Review 2 (12/18) comes before the UDP demo is finished. | Week 13 (35%) | **Active** | High / Medium | On 12/08, Task 4.5 moved to Week 14 and no longer waits on Task 4.4, so only Task 4.6 and the `v0.2.0-udp` release remain for Week 15, and Design Review 2 can show the finished two-process demo. Milestone 3 is now a tagged release with no demo meeting. Each Task 4.4 fix is tested over the Task 4.2b loopback transport, without UDP. All three Week 14 tasks are planned to close on 12/13, so Task 4.6 can start on 12/14. *(Full Team)* |
| **R-09** | Technical | Tasks 4.4 and 4.5 run in the same week and touch the same interface: Task 4.4 moves the egress `Mode` from `Start_Egress` to a generic formal of `Beacon.Bridge`, and the Task 4.5 demos call it. | Week 14 (38%) | **Active** | Medium / Medium | Whichever task lands second updates the demo calls in the same change, so CI stays green on `main`. If Task 4.4 lands first, the demos are written against the new interface. *(Leads: Ryan Tomasko, Hovan Hodges)* |

### Updates for Active Risks
* **Risk R-08 (Active):** The 12/08 re-plan takes Task 4.5 off the chain: it now follows Task 3.7, which is done, and runs in Week 14 alongside Tasks 4.3 and 4.4. Week 15 holds only Task 4.6 and the `v0.2.0-udp` release, and Design Review 2 can show the finished two-process demo instead of a partial one. The slack is still thin. All three Week 14 tasks are planned to finish on 12/13, the last day of the week, and Task 4.4 lists Task 4.3 as a predecessor. Task 4.6 cannot start until Tasks 4.4 and 4.5 are both done, and the release on 12/20 waits for the Task 4.6 CI step. The team will confirm on 12/13 that all three tasks closed as planned.
* **Risk R-09 (Active, New):** Tasks 4.4 and 4.5 were planned for different weeks until 12/08. Now both change code that meets at `Beacon.Bridge`: Task 4.4 changes how the egress task is started, and the Task 4.5 demos start it. The WBS coordination note (12/08) makes the second change to land responsible for updating the demo calls, so `main` never has a broken build between the two merges.

---

## 8. Deliverables and Milestones

### Milestones
| Milestone | Planned | Forecasted | Actual | Status |
| :--- | :---: | :---: | :---: | :--- |
| Initial Research & Design | 10/04 | 10/04 | 10/04 | **Completed** |
| First meeting with AdaCore contact | 10/14 | 10/14 | 10/14 | **Completed** |
| Design Review Presentation Meeting | 10/22 | 10/22 | 10/22 | **Completed** |
| In-Process Backend Demo | 11/22 | 11/20 | 11/20 | **Completed** |
| Cross-Process UDP Demo (`v0.2.0-udp` Release) | 12/13 | 12/20 | — | **In Progress** |
| Design Review Presentation 2 | 12/18 | 12/18 | — | **Not Started** |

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
| GNAT.Sockets UDP Multicast Transport Tuning | 12/06 | 12/13 | — | **In Progress** |
| Bridge Egress & Ingress Task Integration | 12/06 | 12/13 | — | **In Progress** |
| Implement Cross-Process UDP Publish-Receive | 12/13 | 12/13 | — | **In Progress** |
| Headless Cross-Process CI Verification Test | 12/13 | 12/20 | — | **Not Started** |

---

## 9. Attachments

* Policies, delivery modes and publish forms table, 12/08/2026: [https://github.com/H000V/GCU-beacon/blob/main/ARCHITECTURE.md#policies-delivery-modes-and-publish-forms](https://github.com/H000V/GCU-beacon/blob/main/ARCHITECTURE.md#policies-delivery-modes-and-publish-forms)
* Updated schedule after the 12/08 re-plan: [https://github.com/H000V/GCU-beacon/blob/main/docs/GANTT_SCHEDULE_MATRIX.md](https://github.com/H000V/GCU-beacon/blob/main/docs/GANTT_SCHEDULE_MATRIX.md)
* Work Breakdown Structure with Spring 2027 Tasks 6.A to 6.D: [https://github.com/H000V/GCU-beacon/blob/main/docs/WORK_BREAKDOWN_STRUCTURE.md](https://github.com/H000V/GCU-beacon/blob/main/docs/WORK_BREAKDOWN_STRUCTURE.md)

---

## 10. Approvals

| Team Role | Print Name | Signature | Date |
| :--- | :--- | :---: | :---: |
| **Mentor** | Steven Faulkner | | |
| **Core Engineer** | Hovan Hodges | | |
| **Security Engineer** | Ryan Tomasko | | |
| **Network Engineer** | Praise Jibunor | | |
