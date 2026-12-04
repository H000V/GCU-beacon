# STG-455 Weekly Status Update: Beacon
## Week 13 Status Report: Thanksgiving Re-Plan, Wire Header Alignment, Wire & CRC-32 Tests, and Loopback Bridge Tests

**Course:** STG-455: Capstone Project I — Grand Canyon University  
**Project:** Beacon: Typed Publish-Subscribe Messaging Library in Ada  
**Reporting Period:** Week 13 (Ending December 6, 2026; status as of December 2, 2026)  
**Overall Project Progress:** **35% Complete**  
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

**Percent Complete: 35%**  
Week 12 (Nov 23 – Nov 29) was the Thanksgiving break. On 11/30 the team moved every Phase 4 task one week later: Tasks 4.1, 4.2 and 4.2b to Week 13, Tasks 4.3 and 4.4 to Week 14, and Tasks 4.5, 4.6 and **Milestone 3 (Cross-Process UDP Demo)** to Week 15, with the UDP demo now on 12/20. The serial transport tasks (5.1 and 5.2) moved to Spring 2027, and Design Review 2 stays on 12/18 ([`PROJECT_CHARTER.md`](../PROJECT_CHARTER.md) v1.12). Before the break, the team delivered **Milestone 2 (In-Process Backend Demo)** on 11/20 and met with Olivier Henley (AdaCore) the same day ([`STAKEHOLDER_MEETING_2026_11_20.md`](../STAKEHOLDER_MEETING_2026_11_20.md)). His feedback became seven design requirements in the Updated Stakeholder Feedback Form, signed on 11/22: a `Timed_Publish` with one deadline for the whole fan-out, a two-pass fan-out in `Publish`, a per-subscriber `Skipped` counter, a topic-level choice between partial and all-or-nothing delivery, a best-effort network wire, a bounded registry if dynamic registration is ever added, and a table of every policy, delivery mode and publish form combination. None of these is on the fall schedule yet. All three Week 13 tasks were finished by 12/02, four days before the end of the week. **Task 4.2b (In-Memory Loopback Transport & Bridge Tests)** was completed on 11/30: `Beacon.Transport.Loopback` is a bounded in-memory frame queue behind the `Beacon.Transport` interface, and [`tests/src/bridge_tests.adb`](../../tests/src/bridge_tests.adb) runs 36 bridge checks in one process, including malformed frames, a 50-message Reliable round trip and a transport that raises `Socket_Error`. It caught each of three bugs seeded in the bridge. **Task 4.1 (Wire Header Representation Clauses Layout)** was completed on 12/01: GNAT had given `Wire.Header` an alignment of 4, although it is read from buffers that can start at any byte. It now has `Alignment => 1`, `Header'Size` is still 112 bits, so the wire format is unchanged, and the build stops if either value changes. **Task 4.2 (Wire Framing & CRC-32 Unit Test Suite)** was completed on 12/02: `wire_tests` grew from 10 to 44 checks and a new `codec_tests` suite adds 23. All 8,448 single-bit flips per run are rejected with the expected status, six CRC-32 vectors match Python's `zlib`, and the suites caught 6 of 6 seeded `Beacon.Wire` bugs. It passed CI and was merged into `main` on 12/02 ([`TASK_4_2_VERIFICATION_REPORT.md`](../TASK_4_2_VERIFICATION_REPORT.md)). On 12/02, Task 4.4 moved from Praise Jibunor and Hovan Hodges to Ryan Tomasko, and Task 4.5 moved from Praise Jibunor to Hovan Hodges, so the four remaining Phase 4 tasks are spread across all three engineers. Week 14 starts the UDP transport (Task 4.3) and bridge integration (Task 4.4) work that leads to Milestone 3.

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
* **Phase 4: Wire Protocol & UDP Prototype (Weeks 13–15, Nov 30 – Dec 20):** The current operating phase. It moves Beacon to communication between processes: aligning the 14-byte wire frame header defined with Ada representation clauses (Task 4.1), testing framing and IEEE 802.3 CRC-32 integrity checks (Task 4.2), an in-memory loopback transport for bridge tests (Task 4.2b), tuning the UDP multicast transport (Task 4.3), integrating the Ingress/Egress bridge tasks (Task 4.4), and the cross-process demo and CI test (Tasks 4.5 and 4.6). It ends with **Milestone 3: Cross-Process UDP Demo** on 12/20.
* **Phase 5: Design Review 2 & Fall Finish (Week 15, Dec 14 – Dec 18):** Delivers **Milestone 4: Design Review Presentation 2** on 12/18, which presents the UDP work as it stands that day. The serial transport tasks (COBS stream framing over virtual ports, Tasks 5.1 and 5.2) moved to Spring 2027.

The team is currently operating in **Week 13, the first working week of Phase 4**. Tasks 4.1, 4.2 and 4.2b are complete, so Task 4.3 can start before its 12/07 start date. Figure 1 predates the 11/6 and 11/30 schedule updates: it does not show Task 3.7, Task 4.2b, the Thanksgiving break, or Phase 4's move one week later.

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

---

## 5. Accomplishments and Learning

* **Hovan Hodges:**
  * In-Memory Loopback Transport & Bridge Tests, Task 4.2b (Accomplished)
    * Built `Beacon.Transport.Loopback`, a bounded in-memory frame queue whose `Send` never blocks and counts the frames it drops when full, and `bridge_tests`, 36 checks of egress, ingress and a Reliable round trip in one process, with a fault-injection transport and a watchdog for hung bridge tasks. It runs in CI and caught 3 of 3 seeded bridge bugs.
  * Re-Plan Phase 4 for the Thanksgiving Break (Accomplished)
    * Moved every Phase 4 task one week later in the WBS, the Gantt files, the schedule matrix and the charter (v1.12), moved Tasks 5.1 and 5.2 to Spring 2027, and kept Design Review 2 on 12/18.
* **Praise Jibunor:**
  * Wire Header Representation Clauses Layout, Task 4.1 (Accomplished)
    * Added `Alignment => 1` to `Wire.Header` and `Telemetry.Reading` so their overlays are safe at any byte offset on targets that require aligned memory access, fixing the 11/06 code review finding. The header is still 14 bytes, so the wire format is unchanged.
    * Added compile-time checks that stop the build if either record's size or alignment changes, plus an alignment check in `wire_tests`. Full CI passed on 12/01.
* **Ryan Tomasko:**
  * Wire Framing & CRC-32 Unit Test Suite, Task 4.2 (Accomplished)
    * Finish task 4.2 which added automated tests for how Beacon packs messages for the network. Each message is sent as a frame: a 14-byte header (a marker, topic, sequence number, length and CRC-32 checksum) followed by the message data. The main test file went from 10 to 44 checks. They confirm that each header field sits in the right place, that the checksum matches six standard test inputs, and that messages come back unchanged after packing and unpacking at sizes from empty to the 1,024-byte maximum. They also check that every kind of bad frame is refused for the right reason. One test flips each bit of two frames, one at a time, and confirms all 8,448 corrupted versions are refused. A new codec test file, with 23 checks, does the same for the demo's temperature readings, including refusing invalid values like NaN or infinite temperatures.
    * To prove the tests catch real mistakes, I planted six bugs in the code one at a time, and the tests caught every one. All of the project's tests pass, both on this computer and in GitHub's automatic run. I also wrote a verification report and marked Task 4.2 complete in the project documents. Along the way, the tests were built to depend on Praise's Task 4.1 alignment fix, which landed before submission.
* **Team:**
  * Deliver Milestone 2: In-Process Backend Demo (Accomplished, 11/20)
  * Obtain Updated Stakeholder Feedback (Accomplished, 11/22)
    * Met with Olivier Henley on 11/20, recorded the meeting in [`STAKEHOLDER_MEETING_2026_11_20.md`](../STAKEHOLDER_MEETING_2026_11_20.md), and turned his feedback into seven design requirements in the Updated Stakeholder Feedback Form, signed by the team on 11/22.

---

## 6. Work Planned for Next Week

* **Hovan Hodges:**
  * Cross-Process UDP Publish-Receive (Task 4.5)
    * Start the two-process demo built on [`demo/src/net_publisher.adb`](../../demo/src/net_publisher.adb) and [`demo/src/net_subscriber.adb`](../../demo/src/net_subscriber.adb).
* **Praise Jibunor:**
  * GNAT.Sockets UDP Multicast Transport Tuning (Task 4.3)
    * Start and complete task 4.3 (GNAT.Sockets UDP Multicast Transport Tuning)
* **Ryan Tomasko:**
  * Bridge Egress & Ingress Task Integration (Task 4.4)
* **Team:**
  * Begin Design Review Presentation 2 (Milestone 4, 12/18)
  * Add the policy / delivery mode / publish form table to [`ARCHITECTURE.md`](../../ARCHITECTURE.md) (action item from the 11/20 meeting)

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
| **R-08** | Schedule | After the Thanksgiving re-plan, Tasks 4.3 through 4.6 form a chain across Weeks 14 and 15, Milestone 3 falls on 12/20, the last day of the fall schedule, and Design Review 2 (12/18) comes before the UDP demo is finished. | Week 13 (35%) | **Active** | High / Medium | Week 13 finished four days early, so Task 4.3 can start before 12/07. Each Task 4.4 fix is tested over the Task 4.2b loopback transport, without UDP. On 12/02, Task 4.4 moved to Ryan Tomasko and Task 4.5 to Hovan Hodges, so the four chained tasks are spread across all three engineers. The serial transport moved to Spring 2027, and Design Review 2 presents the UDP work as it stands on 12/18. *(Full Team)* |

### Updates for Active Risks
* **Risk R-07 (Resolved):** Thanksgiving week did not hold up Phase 4. The team treated Week 12 as a break and moved Phase 4 one week later on 11/30. Task 4.2b's predecessor changed from Task 4.1 to Task 3.7, because the loopback carries frames as bytes and never reads the header, so Hovan Hodges finished it on 11/30 without waiting. Ryan Tomasko wrote the Task 4.2 suite before Task 4.1 landed, with one check expecting the alignment fix, then rebased it onto Praise Jibunor's 12/01 commit; both suites passed with no changes to `src/`.
* **Risk R-08 (Active, New):** The re-plan leaves no slack at the end of the fall. Tasks 4.3, 4.4, 4.5 and 4.6 depend on each other in that order across Weeks 14 and 15, Milestone 3 now falls on 12/20, and Design Review 2 on 12/18 will show the UDP work before it is finished. Both predecessors of Task 4.3 are done, so it can start early. The team will watch whether Task 4.4 closes by 12/13, since Tasks 4.5 and 4.6 cannot start until it does.

---

## 8. Deliverables and Milestones

### Milestones
| Milestone | Planned | Forecasted | Actual | Status |
| :--- | :---: | :---: | :---: | :--- |
| Initial Research & Design | 10/04 | 10/04 | 10/04 | **Completed** |
| First meeting with AdaCore contact | 10/14 | 10/14 | 10/14 | **Completed** |
| Design Review Presentation Meeting | 10/22 | 10/22 | 10/22 | **Completed** |
| In-Process Backend Demo | 11/22 | 11/20 | 11/20 | **Completed** |
| Cross-Process UDP Demo | 12/13 | 12/20 | — | **In Progress** |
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
| GNAT.Sockets UDP Multicast Transport Tuning | 12/06 | 12/13 | — | **Not Started** |
| Bridge Egress & Ingress Task Integration | 12/06 | 12/13 | — | **Not Started** |

---

## 9. Attachments

* Task 4.2 verification report, merged 12/02: [https://github.com/H000V/GCU-beacon/blob/main/docs/TASK_4_2_VERIFICATION_REPORT.md](https://github.com/H000V/GCU-beacon/blob/main/docs/TASK_4_2_VERIFICATION_REPORT.md)
* Stakeholder meeting notes, 11/20/2026: [https://github.com/H000V/GCU-beacon/blob/main/docs/STAKEHOLDER_MEETING_2026_11_20.md](https://github.com/H000V/GCU-beacon/blob/main/docs/STAKEHOLDER_MEETING_2026_11_20.md)
* Updated schedule after the Thanksgiving re-plan: [https://github.com/H000V/GCU-beacon/blob/main/docs/GANTT_SCHEDULE_MATRIX.md](https://github.com/H000V/GCU-beacon/blob/main/docs/GANTT_SCHEDULE_MATRIX.md)

---

## 10. Approvals

| Team Role | Print Name | Signature | Date |
| :--- | :--- | :---: | :---: |
| **Mentor** | Steven Faulkner | | |
| **Core Engineer** | Hovan Hodges | | |
| **Security Engineer** | Ryan Tomasko | | |
| **Network Engineer** | Praise Jibunor | | |
