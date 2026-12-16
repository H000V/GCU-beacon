# Project Beacon Documentation Index

This directory contains the systems engineering documentation, project charter, schedule, architecture presentations, stakeholder consultations, and compliance specifications for **Project Beacon: Typed Publish-Subscribe Messaging Library in Ada**.

---

## Document Catalog

| Document | Description | Format / Status |
| :--- | :--- | :--- |
| [`PROJECT_CHARTER.md`](PROJECT_CHARTER.md) | **Official Project Charter (v1.11)**<br>Contains the project purpose justification, strategic objectives, requirements, assumptions/constraints, preliminary risk statement, summary milestone schedule, ROM estimated budget, consolidated 3-engineer organization chart, functional requirements matrix, APA references, and CLC industry standards alignment. | Markdown (`.md`) |
| [`STAKEHOLDER_FEEDBACK_FORM.md`](STAKEHOLDER_FEEDBACK_FORM.md) | **Stakeholder Feedback Form & Approvals**<br>Interviews and architectural directives from Olivier Henley (AdaCore GAP) and Steven Faulkner (GCU Mentor), translating feedback into concrete design requirements (timed receive, publisher lockdown, configurable try-publish) with team approvals. | Markdown (`.md`) |
| [`STAKEHOLDER_MEETING_2026_11_20.md`](STAKEHOLDER_MEETING_2026_11_20.md) | **Stakeholder Meeting Notes: Olivier Henley (11/20/2026)**<br>Guidance on stalled publishers (`Timed_Publish`, two-pass fan-out, per-subscriber `Skipped` counter, no library watchdog), topic-level all-or-nothing policy, why reliable UDP egress is out of scope, bounded dynamic registration, and the 2×2×3 policy / mode / publish-form table directive, with action items. | Markdown (`.md`) |
| [`GANTT_SCHEDULE_MATRIX.md`](GANTT_SCHEDULE_MATRIX.md) | **15-Week Gantt Schedule Grid & Matrix**<br>Full semester timeline mapping all 23 tasks and 4 milestones across Weeks 1 to 15, matching the official project spreadsheet matrix, color codes, calendar dates, and Mermaid Gantt visualization. | Markdown (`.md`) |
| [`WORK_BREAKDOWN_STRUCTURE.md`](WORK_BREAKDOWN_STRUCTURE.md) | **Work Breakdown Structure & Fall 2026 Schedule**<br>Comprehensive task catalog covering Phase 1 through Phase 5 (Tasks 1.1 to 5.2, including Tasks 3.7 and 4.2b added 11/06, and Milestones 1 to 4) with person-hour estimates, durations, resource requirements, explicit engineer assignments, and predecessor/successor dependency chains. | Markdown (`.md`) |
| [`beacon.md`](beacon.md) | **Sprint Tasks & Deliverables Reference**<br>Synchronized sprint task listing matching the approved Work Breakdown Structure for immediate developer lookup. | Markdown (`.md`) |
| [`PRESENTATION_SLIDES.md`](PRESENTATION_SLIDES.md) | **Design Review Presentation 1: Slide Deck**<br>Direct Markdown transcription of the 16 slides for the Capstone Design Concepts, Requirements Traceability, and Architectural Trade Study presentation. Includes Mermaid organization charts, Concept 1 & 2 schematics, and the Pugh decision matrix. | Markdown (`.md`) |
| [`DESIGN_CONCEPTS_PRESENTATION.md`](DESIGN_CONCEPTS_PRESENTATION.md) | **Capstone Design Concepts & Architectural Trade Study Document**<br>In-depth architectural specification and complete presentation transcript with embedded speaker notes, requirements traceability matrix, and technical interrogation answers. | Markdown (`.md`) |
| [`SPEAKER_NOTES.md`](SPEAKER_NOTES.md) | **Presentation Speaker Script & Rehearsal Notes**<br>Slide-by-slide verbal script with timed rehearsal windows (13m 45s target) and consolidated 3-person team role allocations across Hovan, Praise, and Ryan. | Markdown (`.md`) |
| [`TASK_3_1_VERIFICATION_REPORT.md`](TASK_3_1_VERIFICATION_REPORT.md) | **Task 3.1 Verification Report**<br>Inductive proof of the best-effort drop-oldest ring arithmetic, drop-counting audit, test results, and the 11/06 addendum documenting the GNATprove proof of `Beacon.Queue` (71/71 checks). | Markdown (`.md`) |
| [`TASK_3_2_VERIFICATION_REPORT.md`](TASK_3_2_VERIFICATION_REPORT.md) | **Task 3.2 Verification Report**<br>Property-based randomized tests of `Beacon.Queue` against a reference model: FIFO order, drop-oldest, ring invariant and drop accounting over 12 million operations, plus a mutation check of the suite. |
| [`TASK_3_3_VERIFICATION_REPORT.md`](TASK_3_3_VERIFICATION_REPORT.md) | **Task 3.3 Verification Report**<br>Multi-task soak of `Beacon.Topic`: 1 kHz for 10 minutes plus concurrent `Publish` and `Try_Publish` floods. `Dropped (Reliable) = 0`, no lost or reordered message, no memory growth, a mutation check, and the Windows timer finding. | Markdown (`.md`) |
| [`TASK_3_4_VERIFICATION_REPORT.md`](TASK_3_4_VERIFICATION_REPORT.md) | **Task 3.4 Verification Report**<br>Jorvik profile and zero-heap audit of the core: pure entry barriers, the timed `Receive` moved to `Beacon.Topic.Timed`, a CI check that builds and runs an instance under `pragma Profile (Jorvik)` with no allocators and no secondary stack, and the deviations from the plan (no `gnatmem`, no embedded runtime). |
| [`TASK_4_2_VERIFICATION_REPORT.md`](TASK_4_2_VERIFICATION_REPORT.md) | **Task 4.2 Verification Report**<br>Wire framing and CRC-32 suite: byte-level layout of the 14-byte header, six CRC-32 vectors, every single-bit flip rejected with the expected status, all `Decode_Status` values, odd-offset frames, `Telemetry.Codecs` round trips and `'Valid_Scalars` rejection, a mutation check, and the Task 4.1 alignment dependency. | Markdown (`.md`) |
| [`TASK_4_4_VERIFICATION_REPORT.md`](TASK_4_4_VERIFICATION_REPORT.md) | **Task 4.4 Verification Report**<br>Bridge egress and ingress fixes: the `Stop` / `Shutdown` life cycle, failure and drop counters, start guards, a test for each over the loopback transport, a mutation check, and the two-process UDP demo on Windows. | Markdown (`.md`) |
| [`TASK_4_5_VERIFICATION_REPORT.md`](TASK_4_5_VERIFICATION_REPORT.md) | **Task 4.5 Verification Report**<br>Two-process UDP demo in both directions: Start/Stop commands, one port per topic, the `Egress_Drops` counter, the `Beacon.Transport.Lossy` transport, what a gap counter cannot see, and 210 repeat runs on Windows. | Markdown (`.md`) |
| [`TASK_4_6_VERIFICATION_REPORT.md`](TASK_4_6_VERIFICATION_REPORT.md) | **Task 4.6 Verification Report**<br>Headless cross-process test: five cases judged by exit status, two of which must fail, the Ubuntu and Windows CI jobs, repeat runs under load, and a check with seeded bugs. | Markdown (`.md`) |
| [`UNSCHEDULED_CHANGES_REPORT.md`](UNSCHEDULED_CHANGES_REPORT.md) | **Code Review Follow-Up (11/06/2026)**<br>Maps each change from the 11/06 repository review to its task, describes the changes that had no task (U-1 to U-5), and records the team's decisions on them. | Markdown (`.md`) |
| [`beacon.gantt`](beacon.gantt) | **Mermaid Gantt Chart**<br>Visual schedule tracking weekly sprint tasks and milestones across Fall 2026 and Spring 2027. | Mermaid Gantt (`.gantt`) |
| [`status_reports/`](status_reports/README.md) | **Weekly Status Reports Directory & Catalog**<br>Chronological catalog containing Weekly Status Updates (SR-01 to SR-06, Weeks 4–9) covering project progress, milestones, risk monitoring, and team transition updates. | Directory / Reports |

---

## Architecture & Schedule Visuals

- System Layering Diagram: [`assets/beacon_architecture_layers.png`](assets/beacon_architecture_layers.png)
- Fall 2026 Gantt Schedule Chart: [`assets/beacon_gantt_chart_fall2026.png`](assets/beacon_gantt_chart_fall2026.png)

---

## Core Repository References

- Architectural Design: [`ARCHITECTURE.md`](../ARCHITECTURE.md)
- Project Readme & Quickstart: [`README.md`](../README.md)
- Alire Crate Specification: [`alire.toml`](../alire.toml)
- GNAT Project File: [`beacon.gpr`](../beacon.gpr)
- SPARK Proof Harness: [`prove/prove.gpr`](../prove/prove.gpr)
- License: [`LICENSE`](../LICENSE) and [`NOTICE`](../NOTICE)
