# Project Beacon: Gantt Schedule & Work Breakdown Matrix
## Fall 2026 15-Week Timeline & Phase Mapping (Weeks 1–15: Sep 07 – Dec 20, 2026)

**Project:** Beacon: Typed Publish-Subscribe Messaging Library in Ada
**Course:** STG-455: Capstone Project I — Grand Canyon University
**Sponsor:** AdaCore (GNAT Academic Program - GAP) & GCU
**Engineering Team:** Hovan Hodges (Core Systems Engineer), Ryan Tomasko (Security & Validation Engineer), Praise Jibunor (Network Systems Engineer)
**Repository:** [`GCU-beacon`](..)

---

## 15-Week Gantt Schedule Grid

*The following grid translates the official project spreadsheet schedule matrix across all 15 weeks of the Fall 2026 semester.*

| Phase | Tasks / Deliverables | W1 | W2 | W3 | W4 | W5 | W6 | W7 | W8 | W9 | W10 | W11 | W12 | W13 | W14 | W15 |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **P1: Environment Setup & Design Decisions** *(Dark Red)* | Toolchain Setup & Build Verification | | | | █ | | | | | | | | | | | |
| | Audit Seed Repository | | | | █ | █ | | | | | | | | | | |
| | Resolve Open Design Decisions | | | | | █ | █ | | | | | | | | | |
| **P2: Timed Receive & Presentation** *(Red)* | Implement Timed Receive in Topic Body | | | | | | | █ | | | | | | | | |
| | Timed Receive Unit Tests & Timeout Checks | | | | | | | █ | | | | | | | | |
| | **Milestone 1 - Design Review Presentation 1** | | | | | | | ★ | | | | | | | | |
| | Harden Protected Queue Entry Barriers | | | | | | | | █ | | | | | | | |
| | Implement Multi-Task Blocking-Publish Test | | | | | | | | █ | | | | | | | |
| **P3: In-Process Soak & Demo Release** *(Orange)* | Verify Best-Effort Drop-Oldest | | | | | | | | | █ | | | | | | |
| | Drop-Oldest Invariant & Property Tests | | | | | | | | | █ | | | | | | |
| | Multi-Task Sustained Soak Stress Test | | | | | | | | | | █ | | | | | |
| | Zero-Heap & Embedded Jorvik Audit | | | | | | | | | | █ | | | | | |
| | Expand Flight Telemetry Demo | | | | | | | | | | | █ | | | | |
| | Tag In-Process Release v0.1.0-inproc | | | | | | | | | | | █ | | | | |
| | Subscriber Lifecycle & Registry Lockdown | | | | | | | | | | | █ | | | | |
| | **Milestone 2 - In-Process Backend Demo** | | | | | | | | | | | ★ | | | | |
| **Break** | Thanksgiving Break (no scheduled work) | | | | | | | | | | | | ░ | | | |
| **P4: Wire Protocol & UDP Prototype** *(Yellow)* | Wire Header Representation Clauses Layout | | | | | | | | | | | | | █ | | |
| | Wire Framing & CRC-32 Unit Test Suite | | | | | | | | | | | | | █ | | |
| | Loopback Transport & Bridge Tests | | | | | | | | | | | | | █ | | |
| | GNAT.Sockets UDP Multicast Transport Tuning | | | | | | | | | | | | | | █ | |
| | Bridge Egress & Ingress Task Integration | | | | | | | | | | | | | | █ | |
| | Implement Cross-Process UDP Publish-Receive | | | | | | | | | | | | | | █ | |
| | Headless Cross-Process CI Verification Test | | | | | | | | | | | | | | | █ |
| | **Milestone 3 - Cross-Process UDP Demo** | | | | | | | | | | | | | | | ★ |
| **P5: Serial Transport & Fall Finish** *(Green)* | Serial Transport Architecture & Stream Framing *(moved to Spring 2027)* | | | | | | | | | | | | | | | |
| | Serial Virtual Port Loopback & Recovery Tests *(moved to Spring 2027)* | | | | | | | | | | | | | | | |
| | **Milestone 4 - Design Review Presentation 2** | | | | | | | | | | | | | | | ★ |

*Schedule change (11/30/2026): Week 12 (Nov 23 – Nov 29) was the Thanksgiving break, so Phase 4 and Milestone 3 moved one week later. Tasks 5.1 and 5.2 moved to Spring 2027 and will be scheduled in the end-of-fall re-plan. Design Review 2 stays on Dec 18, two days before Milestone 3.*

*Schedule change (12/08/2026): Task 4.5 moved from Week 15 to Week 14, alongside Tasks 4.3 and 4.4. Its predecessor is now Task 3.7 instead of Task 4.4, and Task 4.6 follows both Task 4.4 and Task 4.5. Milestone 3 stays on Dec 20.*

*Milestone change (12/08/2026): Milestone 3 has no demo meeting. The demo ships in the tagged release `v0.2.0-udp` on Dec 20.*

*Spring additions (12/08/2026): Tasks 6.A–6.D (two-pass fan-out in `Publish`, a per-subscriber `Skipped` counter, `Timed_Publish`, and a per-topic delivery policy) come from the 11/20 stakeholder meeting. Like Tasks 5.1 and 5.2, they are dated in the end-of-fall re-plan.*

---

## Calendar Dates & Week Mapping

| Week | Date Range (2026) | Primary Engineering Focus | Milestones / Gates |
| :---: | :---: | :--- | :--- |
| **W1** | Sep 07 – Sep 13 | Project Initiation & Academic Semester Start | — |
| **W2** | Sep 14 – Sep 20 | Team Charter & Role Distribution | — |
| **W3** | Sep 21 – Sep 27 | Repository Provisioning & Pre-flight Setup | — |
| **W4** | Sep 28 – Oct 04 | Toolchain Setup & GNAT 2022 Verification | Task 1.1 Complete |
| **W5** | Oct 05 – Oct 11 | Seed Code Audit & Design Decision Preparation | Task 1.2 Complete |
| **W6** | Oct 12 – Oct 18 | Stakeholder Interviews (Oct 14–15), Architectural Decisions Trade Study & Requirements Finalization | Task 1.3 Complete |
| **W7** | Oct 19 – Oct 25 | Timed `Receive` Implementation & Unit Test Suite | **Milestone 1 (Design Review 1)** |
| **W8** | Oct 26 – Nov 01 | Protected Entry Barrier Hardening & Multi-Task Blocking Tests | Phase 2 Complete |
| **W9** | Nov 02 – Nov 08 | Ring Buffer Drop-Oldest Verification & Property Tests | Tasks 3.1 & 3.2 Complete |
| **W10** | Nov 09 – Nov 15 | Multi-Task Sustained Soak Stress Test & Jorvik Zero-Heap Audit | Tasks 3.3 & 3.4 Complete |
| **W11** | Nov 16 – Nov 22 | Flight Telemetry Demo, Subscriber Lifecycle & Registry Lockdown, Release Tagging | **Milestone 2 (`v0.1.0-inproc`)** |
| **W12** | Nov 23 – Nov 29 | Thanksgiving Break (no scheduled work) | — |
| **W13** | Nov 30 – Dec 06 | 14-Byte Wire Header Representation Clauses, CRC-32 Tests & Loopback Bridge Tests | Tasks 4.1, 4.2 & 4.2b Complete |
| **W14** | Dec 07 – Dec 13 | GNAT.Sockets UDP Multicast Tuning, Bridge Tasks Integration & Cross-Process Dual-Terminal Publishing | Tasks 4.3, 4.4 & 4.5 Complete |
| **W15** | Dec 14 – Dec 20 | Headless Cross-Process CI Testing & `v0.2.0-udp` Release (serial UART transport moved to Spring 2027) | **Milestone 4 (Design Review 2, Dec 18)**, **Milestone 3 (UDP Demo & `v0.2.0-udp` Release, Dec 20)** |

---

## Mermaid Visual Schedule

```mermaid
gantt
    title Beacon: Fall 2026 Gantt Schedule (Weeks 1 - 15)
    dateFormat  YYYY-MM-DD
    axisFormat  %b %d
    tickInterval 1week

    section P1: Environment & Design (Sep 07 - Oct 18)
    Toolchain Setup & Build Verification          :done, p1_1, 2026-09-28, 2026-10-04
    Audit Seed Repository                          :done, p1_2, 2026-09-28, 2026-10-11
    Resolve Open Design Decisions                  :done, p1_3, 2026-10-05, 2026-10-18

    section P2: Timed Receive & Presentation (Oct 19 - Nov 01)
    Implement Timed Receive in Topic Body          :done, p2_1, 2026-10-19, 2026-10-25
    Timed Receive Unit Tests & Timeout Checks      :done, p2_2, 2026-10-19, 2026-10-25
    Milestone 1 - Design Review Presentation 1     :milestone, m1, 2026-10-22, 0d
    Harden Protected Queue Entry Barriers          :done, p2_3, 2026-10-26, 2026-11-01
    Implement Multi-Task Blocking-Publish Test     :active, p2_4, 2026-10-26, 2026-11-01

    section P3: In-Process Soak & Demo Release (Nov 02 - Nov 22)
    Verify Best-Effort Drop-Oldest                 :done, p3_1, 2026-11-02, 2026-11-08
    Drop-Oldest Invariant & Property Tests         :active, p3_2, 2026-11-02, 2026-11-08
    Multi-Task Sustained Soak Stress Test          :p3_3, 2026-11-09, 2026-11-15
    Zero-Heap & Embedded Jorvik Audit              :p3_4, 2026-11-09, 2026-11-15
    Expand Flight Telemetry Demo                   :p3_5, 2026-11-16, 2026-11-22
    Tag In-Process Release v0.1.0-inproc           :p3_6, 2026-11-16, 2026-11-22
    Subscriber Lifecycle & Registry Lockdown       :p3_7, 2026-11-16, 2026-11-22
    Milestone 2 - In-Process Backend Demo          :milestone, m2, 2026-11-22, 0d

    %% Week 12 (Nov 23 - Nov 29) was the Thanksgiving break: Phase 4 moved one week later (11/30/2026).
    section P4: Wire Protocol & UDP Prototype (Nov 30 - Dec 20)
    Wire Header Representation Clauses Layout      :p4_1, 2026-11-30, 2026-12-06
    Wire Framing & CRC-32 Unit Test Suite          :p4_2, 2026-11-30, 2026-12-06
    Loopback Transport & Bridge Tests              :done, p4_2b, 2026-11-30, 2026-12-06
    GNAT.Sockets UDP Multicast Transport Tuning    :p4_3, 2026-12-07, 2026-12-13
    Bridge Egress & Ingress Task Integration       :p4_4, 2026-12-07, 2026-12-13
    %% Task 4.5 moved one week earlier, to Week 14 (12/08/2026).
    Implement Cross-Process UDP Publish-Receive    :p4_5, 2026-12-07, 2026-12-13
    Headless Cross-Process CI Verification Test    :p4_6, 2026-12-14, 2026-12-20
    %% Milestone 3 has no demo meeting: the demo ships in the v0.2.0-udp tagged release (12/08/2026).
    Milestone 3 - Cross-Process UDP Demo           :milestone, m3, 2026-12-20, 0d

    %% Tasks 5.1 and 5.2 (serial transport) moved to Spring 2027, dated in the end-of-fall re-plan.
    section P5: Fall Finish (Dec 14 - Dec 18)
    Milestone 4 - Design Review Presentation 2     :milestone, m4, 2026-12-18, 0d
```
