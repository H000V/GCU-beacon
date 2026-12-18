# Project Beacon: Weekly Status Reports Catalog
## STG-455 Capstone Project I — Grand Canyon University

This directory catalogs the weekly progress updates and status reports submitted for **Project Beacon: Typed Publish-Subscribe Messaging Library in Ada**, developed in partnership with **AdaCore (GNAT Academic Program - GAP)**.

---

## Weekly Status Reports Summary

| Report ID | Reporting Week | End Date | Completion % | Primary Focus & Major Deliverables | Document Link |
| :---: | :---: | :---: | :---: | :--- | :--- |
| **SR-01** | **Week 4** | 10/04/2026 | **1%** | Project initiation, toolchain setup (GNAT 2022 / Alire), initial repository review, and first contact with AdaCore mentor Olivier Henley. | [`STATUS_REPORT_01_OCT_04.md`](STATUS_REPORT_01_OCT_04.md) |
| **SR-02** | **Week 5** | 10/11/2026 | **3%** | Seed repository architecture audit, project charter formulation, roles & responsibilities finalization, and initial research into SPARK verification. | [`STATUS_REPORT_02_OCT_11.md`](STATUS_REPORT_02_OCT_11.md) |
| **SR-03** | **Week 6** | 10/18/2026 | **5%** | Stakeholder consultations with Olivier Henley (AdaCore) and Steven Faulkner (GCU), requirements matrix formulation, and Design Review 1 preparation. | [`STATUS_REPORT_03_OCT_18.md`](STATUS_REPORT_03_OCT_18.md) |
| **SR-04** | **Week 7** | 10/25/2026 | **7%** | Successful delivery of **Milestone 1: Design Review Presentation 1**, team roster consolidation (Ryan Tomasko assumes Validation role), and kickoff of Timed `Receive`. | [`STATUS_REPORT_04_OCT_25.md`](STATUS_REPORT_04_OCT_25.md) |
| **SR-05** | **Week 8** | 11/01/2026 | **10%** | Implementation of timed `Receive` with its first unit tests (Task 2.1; Task 2.2 still in progress at report time), closure of Open Design Decision 3, and planning of protected entry barrier hardening for Phase 2 completion. | [`STATUS_REPORT_05_NOV_01.md`](STATUS_REPORT_05_NOV_01.md) |
| **SR-06** | **Week 9** | 11/08/2026 | **13%** | Hardening protected queue barriers with CPP (Task 2.3), formal inductive proof and Ada Type_Invariant verification for Best-Effort ring buffer drop-oldest arithmetic (Task 3.1), then a full GNATprove proof of `Beacon.Queue` (71/71 checks). | [`STATUS_REPORT_06_NOV_08.md`](STATUS_REPORT_06_NOV_08.md) |
| **SR-07** | **Week 10** | 11/15/2026 | **19%** | Jorvik profile and zero-heap compliance of the core (Task 3.4), multi-task blocking-publish test closing Phase 2 (Task 2.4), drop-oldest property tests (Task 3.2), and the 11/6 code review follow-up plan (Tasks 3.7 and 4.2b added). | [`STATUS_REPORT_07_NOV_15.md`](STATUS_REPORT_07_NOV_15.md) |
| **SR-08** | **Week 11** | 11/22/2026 | **28%** | Subscriber lifecycle and registry lockdown (Task 3.7), flight telemetry demo (Task 3.5), soak test completion (Task 3.3), and the `v0.1.0-inproc` release tagged after a green CI run (Task 3.6). Milestone 2 forecast for 11/20. | [`STATUS_REPORT_08_NOV_22.md`](STATUS_REPORT_08_NOV_22.md) |
| **SR-09** | **Week 13** | 12/06/2026 | **35%** | Milestone 2 delivered 11/20 and updated stakeholder feedback signed 11/22; Phase 4 moved one week later for the Thanksgiving break (Week 12); loopback transport and bridge tests (Task 4.2b), wire header `Alignment => 1` (Task 4.1), and the wire framing and CRC-32 test suite (Task 4.2) all finished by 12/02. | [`STATUS_REPORT_09_DEC_06.md`](STATUS_REPORT_09_DEC_06.md) |
| **SR-10** | **Week 14** | 12/13/2026 | **38%** | Task 4.5 moved into Week 14 and Milestone 3 changed to the `v0.2.0-udp` tagged release with no demo meeting (12/08); policy / delivery mode / publish form table and watchdog section in `ARCHITECTURE.md`; Spring 2027 Tasks 6.A–6.D added from the 11/20 meeting; UDP transport tuning (Task 4.3), bridge integration (Task 4.4) and the cross-process demo (Task 4.5) in progress, planned for 12/13. | [`STATUS_REPORT_10_DEC_13.md`](STATUS_REPORT_10_DEC_13.md) |
| **SR-11** | **Week 15** | 12/20/2026 | **46%** | Fall work completed: UDP transport tuning (Task 4.3), bridge integration (Task 4.4), the two-way cross-process demo (Task 4.5) and its CI test on Ubuntu and Windows (Task 4.6); **Milestone 3** delivered 12/16 as `v0.2.0-udp`, with the demo fix `v0.2.1-udp`; **Milestone 4: Design Review Presentation 2** delivered 12/18; work planned for Jan 11 – Jan 17, 2027. | [`STATUS_REPORT_11_DEC_20.md`](STATUS_REPORT_11_DEC_20.md) |

---

## Milestone Progress Snapshot

| Milestone Gate | Target Date | Current Status | Notes |
| :--- | :---: | :---: | :--- |
| **Initial Research & Design** | 10/04/2026 | **Completed** | Seed codebase audited, toolchains verified. |
| **First Meeting with AdaCore Mentor** | 10/14/2026 | **Completed** | Consultation with Olivier Henley (UX & GAP Coordinator). |
| **Design Review Presentation 1 (Milestone 1)** | 10/22/2026 | **Completed** | Delivered formal 15-minute presentation and trade study defense. |
| **In-Process Backend Demo (Milestone 2)** | 11/22/2026 | **Completed** | Release `v0.1.0-inproc` tagged 11/18/2026 (Task 3.6); demo delivered 11/20/2026. |
| **Cross-Process UDP Demo (Milestone 3)** | 12/20/2026 | **Completed** | Release [`v0.2.0-udp`](https://github.com/H000V/GCU-beacon/releases/tag/v0.2.0-udp) tagged 12/16/2026, with no demo meeting (12/08). [`v0.2.1-udp`](https://github.com/H000V/GCU-beacon/releases/tag/v0.2.1-udp), the same day, fixes the demo on Windows. Moved from 12/13 to 12/20 in the 11/30 Thanksgiving re-plan. |
| **Design Review Presentation 2 (Milestone 4)** | 12/18/2026 | **Completed** | Presented the concept comparison and the finished two-process demo, and recommended static topics as the final design. |

---

## Risk Log & Evolution Across Reports

```
+-------------------------------------------------------------------------------------------------+
| RISK DESCRIPTION                       INITIAL LOG    CURRENT STATUS   MITIGATION STRATEGY      |
+-------------------------------------------------------------------------------------------------+
| Ada 2022 & SPARK Language Learning     Week 4 (1%)    Monitored        Ongoing study of Ada RM  |
| Curve & Verification Complexity                                        and AdaCore tutorials.   |
|-------------------------------------------------------------------------------------------------|
| Open Design Ambiguities (Receive       Week 5 (3%)    Resolved         Timed Receive done in    |
| timeouts, registry lockdown, try-pub)                 (Week 11)        Week 8. Registry         |
|                                                                        lockdown and             |
|                                                                        Delete_Subscriber done   |
|                                                                        in Task 3.7 (11/16).     |
|                                                                        Configurable Try_Publish |
|                                                                        (FR-08) deferred to      |
|                                                                        Spring 2027.             |
|-------------------------------------------------------------------------------------------------|
| Team Member Withdrawal & Roster        Week 7 (7%)    Resolved         Team consolidated into   |
| Transition                                                             3-member structure; Ryan |
|                                                                        Tomasko assumed all      |
|                                                                        Validation duties.       |
|-------------------------------------------------------------------------------------------------|
| Embedded Profile & Zero-Heap           Week 6 (5%)    Mitigated        Task 3.4 (11/12): core   |
| Compliance (Jorvik)                                   (Week 10)        builds and runs under    |
|                                                                        Jorvik with no-heap and  |
|                                                                        no-secondary-stack       |
|                                                                        restrictions in CI. Not  |
|                                                                        run on an embedded       |
|                                                                        runtime yet.             |
|-------------------------------------------------------------------------------------------------|
| Multi-Task Synchronization &           Week 8 (10%)   Mitigated        Ceiling Priority Protocol|
| Protected Barrier Concurrency                                          in gnat.adc and priority |
|                                                                        aspects on queues.       |
|-------------------------------------------------------------------------------------------------|
| High-Frequency Soak Stress &           Week 9 (13%)   Mitigated        Task 3.3 soak (11/15)    |
| Task Scheduling Jitter (Task 3.3)                     (Week 11)        runs in CI;              |
|                                                                        Dropped(Reliable) = 0.   |
|                                                                        Windows timer tick (16   |
|                                                                        ms) dominates desktop    |
|                                                                        timing: use Linux CI.    |
|                                                                        See Task 3.3 report.     |
|-------------------------------------------------------------------------------------------------|
| Code Review Follow-Up Compressing      Week 10 (16%)  Resolved         Tasks 3.5 and 3.7 closed |
| Week 11 Before Milestone 2                            (Week 11)        11/16 and Task 3.6 on    |
|                                                                        11/18, ahead of the      |
|                                                                        11/22 plan.              |
|-------------------------------------------------------------------------------------------------|
| Thanksgiving Week Holding Three        Week 11 (28%)  Resolved         Week 12 became a break;  |
| Phase 4 Tasks (4.1, 4.2, 4.2b)                        (Week 13)        Phase 4 moved one week   |
|                                                                        later on 11/30. Task     |
|                                                                        4.2b no longer waits on  |
|                                                                        4.1. All three done by   |
|                                                                        12/02.                   |
|-------------------------------------------------------------------------------------------------|
| No Slack Left in Phase 4 (Tasks 4.3    Week 13 (35%)  Resolved         Task 4.5 moved to Week 14|
| to 4.6 chained; Milestone 3 on 12/20,                 (Week 15)        on 12/08. Task 4.6 and   |
| after Design Review 2 on 12/18)                                        v0.2.0-udp closed 12/16, |
|                                                                        four days early.         |
|-------------------------------------------------------------------------------------------------|
| Tasks 4.4 and 4.5 in the Same Week     Week 14 (38%)  Resolved         Task 4.4 landed first    |
| Touching the Bridge Interface (egress                 (Week 15)        (12/15); Task 4.5 was    |
| Mode becomes a generic formal)                                         written against the new  |
|                                                                        interface (12/16).       |
|-------------------------------------------------------------------------------------------------|
| UDP Link Only Run on One Computer;     Week 15 (46%)  Active           Distributed demo on      |
| Loss Between Devices Unknown                                           separate devices by Jan  |
|                                                                        31. Losses are counted at|
|                                                                        each stage.              |
|-------------------------------------------------------------------------------------------------|
| Spring Tasks 5.1, 5.2 and 6.A to 6.D   Week 15 (46%)  Active           Finish the spring re-plan|
| Have No Dates Yet                                                      in the week of Jan 11.   |
|                                                                        The early SPARK proof    |
|                                                                        frees about 3 weeks.     |
+-------------------------------------------------------------------------------------------------+
```

---

## Engineering Team & Stakeholders

* **Core Systems Engineer:** Hovan Hodges  
* **Security & Validation Engineer:** Ryan Tomasko  
* **Network Systems Engineer:** Praise Jibunor  
* **Faculty Advisor & Mentor:** Steven Faulkner (Grand Canyon University)  
* **Industry Sponsor & Mentor:** Olivier Henley (AdaCore GAP Coordinator)  

---

## Related Documentation Links

* Central Documentation Index: [`docs/README.md`](../README.md)
* Project Charter: [`docs/PROJECT_CHARTER.md`](../PROJECT_CHARTER.md)
* Work Breakdown Structure (WBS): [`docs/WORK_BREAKDOWN_STRUCTURE.md`](../WORK_BREAKDOWN_STRUCTURE.md)
* 15-Week Gantt Schedule Grid: [`docs/GANTT_SCHEDULE_MATRIX.md`](../GANTT_SCHEDULE_MATRIX.md)
* Stakeholder Feedback Form: [`docs/STAKEHOLDER_FEEDBACK_FORM.md`](../STAKEHOLDER_FEEDBACK_FORM.md)
* Task 3.1 Verification Report: [`docs/TASK_3_1_VERIFICATION_REPORT.md`](../TASK_3_1_VERIFICATION_REPORT.md)
* Policies, Delivery Modes and Publish Forms: [`ARCHITECTURE.md`](../../ARCHITECTURE.md#policies-delivery-modes-and-publish-forms)
* Mermaid Gantt Chart: [`docs/beacon.gantt`](../beacon.gantt)
