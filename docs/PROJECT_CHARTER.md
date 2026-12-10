# AdaCore & Grand Canyon University
# BEACON: Typed Publish-Subscribe Messaging Library in Ada
## Project Charter

**Version:** 1.15  
**Date:** October 4, 2026  
**Course:** STG-455: Capstone Project I  
**Institution:** Grand Canyon University (GCU)  
**Instructor:** Professor Dwight Farris  
**Team Mentor:** Steven Faulkner (GCU)  
**Industry Partner & Sponsor:** AdaCore (GNAT Academic Program - GAP Coordinator: Olivier Henley)  

---

## Revision History

| Date | Version | Description | Author |
| :--- | :--- | :--- | :--- |
| 10/04/2026 | 1.00 | Initial Project Charter Creation | H. Hodges, R. Tomasko, P. Jibunor |
| 10/28/2026 | 1.10 | Team Consolidation (Ryan Tomasko assumes all Validation Engineer duties) | H. Hodges, R. Tomasko, P. Jibunor |
| 11/06/2026 | 1.11 | Milestone schedule aligned with the Work Breakdown Structure (28 weeks, Milestones 1–8); configurable `Try_Publish` formally deferred | H. Hodges, R. Tomasko, P. Jibunor |
| 11/30/2026 | 1.12 | Week 12 marked as the Thanksgiving break: Phase 4 and Milestone 3 moved one week later (Milestone 3 on Dec 20); serial transport (Tasks 5.1 and 5.2) moved to Spring 2027; Design Review 2 stays on Dec 18 | H. Hodges |
| 12/08/2026 | 1.13 | Task 4.5 (cross-process UDP publish-receive) moved one week earlier, to Week 14 (Dec 07 – Dec 13), alongside Tasks 4.3 and 4.4; Milestone 3 stays on Dec 20 and Design Review 2 on Dec 18 | H. Hodges |
| 12/08/2026 | 1.14 | Milestone 3 is delivered as the tagged release `v0.2.0-udp`, with no demo meeting | H. Hodges |
| 12/08/2026 | 1.15 | Appendix A: the deferred all-or-nothing requirement (FR-08) becomes a per-topic delivery policy, Task 6.D in Spring 2027, following the 11/20 stakeholder meeting | H. Hodges |

---

## Table of Contents

1. [Project / Purpose Justification](#project--purpose-justification)
2. [Objectives and Success Criteria](#objectives-and-success-criteria)
3. [Requirements](#requirements)
4. [Project Assumptions and / or Constraints](#project-assumptions-and--or-constraints)
   * [Constraints](#constraints)
   * [Assumptions](#assumptions)
5. [Preliminary Risk Statement](#preliminary-risk-statement)
6. [Summary Milestone Schedule](#summary-milestone-schedule)
7. [Summary Estimated Budget](#summary-estimated-budget)
8. [Project Organization](#project-organization)
   * [Project Organization Chart](#project-organization-chart)
   * [Roles and Responsibilities](#roles-and-responsibilities)
9. [Appendices](#appendices)
   * [Appendix A: Functional Requirements Matrix](#appendix-a-functional-requirements-matrix)
   * [Appendix B: References](#appendix-b-references)
   * [Appendix C: Industry Standards Alignment](#appendix-c-industry-standards-alignment)

---

## Project / Purpose Justification

The purpose of the **Beacon** project is to develop a typed publish-subscribe messaging library in Ada for both in-process and cross-process desktop communication. 

By relying on Ada generics instead of the untyped byte buffers common in C or C++ systems (such as ROS 2 and traditional DDS implementations), Beacon eliminates silent runtime type-casting errors and ensures that publishers and subscribers agree on message types at compile time. 

The system requirements mandate the creation of task-safe, bounded queues with explicit **Reliable** (blocking) and **Best_Effort** (dropping oldest) delivery modes, alongside a UDP multicast network backend using representation clauses for deterministic message framing without dynamic heap allocation.

---

## Objectives and Success Criteria

The primary goal of the Beacon project is to deliver a functional, type-safe publish-subscribe messaging library in Ada that eliminates silent runtime type-casting errors common in traditional C/C++ systems. 

By leveraging Ada generics and bounded protected queues, the project provides explicit reliable and best-effort delivery modes without relying on dynamic heap allocation. Strategically, this outcome expands AdaCore’s ecosystem by supplying load-bearing middleware critical for high-reliability industries like aerospace and robotics. 

Project success will be measured by:
- Absolute type safety with zero untyped byte buffers in the public API.
- A 100% success rate in preventing silent message drops under sustained load for reliable queues.
- Achieving a Silver-level SPARK proof for memory safety on the ring buffer implementation.
- Successfully publishing the `adacore_beacon` library as an Alire crate.

### Strategic Alignment Matrix

| Business Strategy Objective | Project Objective |
| :--- | :--- |
| **Expand the Ada software ecosystem** into high-reliability markets (such as robotics and aerospace) by providing robust, load-bearing middleware infrastructure. | Successfully publish the `adacore_beacon` library to the community index as an Alire crate, measured by a clean installation and build process using standard `alr` commands. |
| **Improve software reliability and technical efficiency** by eliminating runtime type-casting overhead and the risk of silent errors. | Achieve absolute compile-time type safety by utilizing Ada generics, guaranteeing zero untyped byte buffers or `void*` casts within the public API. |
| **Reduce long-term debugging costs and mitigate runtime memory failures** through formal software verification. | Achieve a Silver-level SPARK proof using GNATprove on the `Beacon.Queue` package to mathematically guarantee that ring buffer index arithmetic never exceeds array bounds and fill counts remain accurate. |
| **Ensure strict operational process improvements** through verifiable, bounded data delivery guarantees without relying on dynamic heap allocation. | Implement task-safe bounded protected queues that demonstrate a 100% success rate in preventing silent message drops under sustained load when configured in reliable mode. |

---

## Requirements

1. **Send typed messages:** Each topic carries one specific kind of message, and the compiler rejects anything else.
2. **Use fixed-size queues:** Each subscriber has an inbox that never grows dynamically at runtime.
3. **Support two delivery modes:**
   - **Reliable:** Guarantees zero message loss by blocking the publisher on queue saturation.
   - **Best-Effort:** Drops the oldest message when the inbox is full, incrementing an atomic drop counter.
4. **Operate across environments:** Work seamlessly inside one program (in-process) and between separate programs over a network (cross-process).
5. **Formally proven safe and secure:** Core queue buffer index operations and invariants are formally verified with SPARK.
6. **Include tests and demonstrations:** Provide automated test suites and a demonstration application exhibiting both delivery modes under concurrent load.
7. **Package for distribution:** Publish as an open-source Alire package installable by any developer, accompanied by comprehensive architectural documentation.

---

## Project Assumptions and / or Constraints

The Beacon capstone project operates under several strict technical, operational, and architectural constraints, alongside specific environmental assumptions.

### Constraints

* **Compile-Time Type Safety:** The library must use Ada generics exclusively for message type definition; untyped byte buffers, `void*` casts, and `System.Address` payloads are prohibited in the public API.
* **Bounded Memory Allocation:** All subscriber queues must be statically bounded at instantiation with no dynamic growth, ensuring zero heap allocation occurs within the core [`src/`](../src) directory.
* **Network Independence in Core:** The in-process backend ([`src/beacon-topic.ads`](../src/beacon-topic.ads) and [`src/beacon-queue.ads`](../src/beacon-queue.ads)) must compile and run completely free of any network dependencies or socket libraries.
* **Wire Framing Discipline:** Message framing for the network transport must be implemented using Ada representation clauses overlaid on records, strictly avoiding manual byte-packing via bit-shifts and masks.

### Assumptions

* **Operating Environment:** The cross-process network backend will operate on a standard desktop operating system connected to a local area network (LAN) supporting UDP multicast routing (RFC 1112).
* **Embedded Target Capability:** If the stretch goal of an embedded target is pursued, it is assumed that it will only support the in-process backend; furthermore, a Zero Footprint Profile (ZFP) runtime will require bypassing the protected `Beacon.Topic` package and using the pure `Beacon.Queue` directly.
* **Proof Tooling Compatibility:** The GNATprove tooling will successfully utilize the `Relaxed_Initialization` aspect to verify the array buffer, as `Element_Type` may not have default initialization.

---

## Preliminary Risk Statement

| Risk Identified | Root Cause / Context | Mitigation Strategy |
| :--- | :--- | :--- |
| **Exploits / Backdoors from Coding Inexperience** | Potential vulnerabilities or logic flaws resulting from team members' initial learning curve with Ada tasking and memory semantics. | Implement rigorous automated unit testing (hand-written Ada test executables), peer code reviews, mentor signoffs, and a thorough final code-hardening and polishing audit. |
| **In-Transit Message Injection & Tampering** | Malicious tasks injecting or altering payloads over the network transport. | Implement IEEE 802.3 CRC-32 frame validation on wire headers and evaluate transport-level payload encryption. |
| **Generic Instantiation & Type Constraints** | Complex generic parameterization potentially limiting supported message types or causing compilation/elaboration issues. | Frequently test generic instantiations across primitive, record, and composite types in continuous integration builds. |

---

## Summary Milestone Schedule

The schedule below follows the [Work Breakdown Structure](WORK_BREAKDOWN_STRUCTURE.md) and [`beacon.gantt`](beacon.gantt), which hold the task-level dates, owners and dependencies. Fall 2026 is Weeks 1–15; Spring 2027 is Weeks 16–28, after the winter break (Dec 20 – Jan 03) and with a spring break code freeze (Mar 15 – Mar 21).

| Timeline | Milestone Goals & Deliverables |
| :--- | :--- |
| **Weeks 1–6 (Sep 07 – Oct 18): Environment Setup & Design Decisions** | • Toolchain setup and build verification (Alire, GNAT 2022).<br>• Audit of the seed repository.<br>• Open design decisions resolved with stakeholders (Oct 14–15). |
| **Weeks 7–8 (Oct 19 – Nov 01): Timed Receive & Design Review 1** | • Timed `Receive` with unit tests.<br>• Protected queue entry barriers hardened with the Ceiling Priority Protocol; multi-task blocking-publish test.<br>• **Milestone 1:** Design Review Presentation 1 (Oct 22). |
| **Weeks 9–11 (Nov 02 – Nov 22): In-Process Soak & Demo Release** | • Drop-oldest ring buffer verified (GNATprove proof of `Beacon.Queue`) and property tests.<br>• Multi-task soak test; zero-heap and Jorvik profile audit; subscriber lifecycle and registry lockdown.<br>• **Milestone 2:** In-process backend demo and `v0.1.0-inproc` release (Nov 22). |
| **Week 12 (Nov 23 – Nov 29): Thanksgiving Break** | • No scheduled work. Phase 4 starts one week later (schedule change of 11/30/2026). |
| **Weeks 13–15 (Nov 30 – Dec 20): Wire Protocol & UDP Prototype** | • 14-byte representation-claused wire header with CRC-32 tests; loopback transport and bridge tests.<br>• UDP multicast transport and bridge tasks; first cross-process publish and receive with headless CI.<br>• **Milestone 3:** Cross-process UDP demo and `v0.2.0-udp` release (Dec 20), with no demo meeting. |
| **Week 15 (Dec 14 – Dec 18): Fall Finish** | • **Milestone 4:** Design Review Presentation 2 (Dec 18), presenting the UDP work as it stands that day.<br>• The serial transport (Tasks 5.1 and 5.2) moved to Spring 2027 and is scheduled in the end-of-fall re-plan. |
| **Weeks 16–19 (Jan 04 – Jan 31): Distributed Demo & Hardening** | • Multi-publisher sequence-gap tracking; distributed sensor nodes and ground station dashboard.<br>• Cross-platform builds; dynamic UDP/serial transport switch; multi-node soak test.<br>• **Milestone 5:** Full distributed system signoff (Jan 31). |
| **Weeks 20–25 (Feb 01 – Mar 14): SPARK Proof & Development Finish** | • SPARK proof work on `Beacon.Queue` (Silver completed early in Week 9; this block is re-planned at the end of fall).<br>• Node failover and reconnect hardening; memory and zero-leak profiling; feature freeze.<br>• **Milestone 6:** Pre-spring break code freeze (Mar 14). |
| **Week 26 (Mar 22 – Mar 28): Benchmarking & Loss Profiling** | • Latency and jitter microbenchmarks; physical LAN multicast loss profiling; protected queue lock contention analysis. |
| **Week 27 (Mar 29 – Apr 04): Packaging & DDS Comparative Paper** | • Alire manifest (`adacore_beacon`) and clean-room crate verification.<br>• Beacon vs. OMG DDS comparative whitepaper; API reference and quickstart guide.<br>• **Milestone 7:** Packaging and whitepaper signoff (Apr 04). |
| **Week 28 (Apr 05 – Apr 12): Final Defense & Alire Publish** | • Multi-laptop live demonstration rehearsal; submission of `adacore_beacon` to the Alire community index.<br>• **Milestone 8:** Senior capstone final defense (Apr 12). |

---

## Summary Estimated Budget

The forecasted budget for the Beacon project is **\$1,400.00**, funded through Grand Canyon University (GCU). This forecasted amount will be adjusted during the Concept Development, Planning, and Requirements Analysis Phases to derive a more precise budget.

| Rough Order of Magnitude (ROM) Item | ROM Estimate | Notes / Vendor |
| :--- | :--- | :--- |
| Developer Toolchains (Alire, GNAT compiler, VS Code, GitHub, Discord) | \$0.00 | Free / Open-Source Academic Licenses |
| Claude & AI Pair-Programming Subscriptions | \$200.00 / month | Project Research & Accelerated Development |
| **Total Forecasted Project Budget** | **\$1,400.00** | Allocated via GCU Capstone Sponsorship |

---

## Project Organization

### Project Organization Chart

```mermaid
flowchart TD
    Sponsor["Project Sponsor<br/><b>AdaCore (Olivier Henley)</b>"]
    Supply["Project Supply Management<br/><b>GCU (Prof. Dwight Farris)</b>"]
    Advisor["Faculty Advisor / Mentor<br/><b>GCU (Steven Faulkner)</b>"]

    Team["Beacon Engineering Team"]
    Hovan["<b>Hovan Hodges</b><br/>Core Systems Engineer<br/><i>Architecture & Formal Proofs</i>"]
    Praise["<b>Praise Jibunor</b><br/>Network Systems Engineer<br/><i>Framing, Transports & Multicast</i>"]
    Ryan["<b>Ryan Tomasko</b><br/>Security & Validation Engineer<br/><i>Harnesses, Hardening & Verification</i>"]

    Sponsor --> Team
    Supply --> Team
    Advisor --> Team

    Team --> Hovan
    Hovan --> Praise
    Hovan --> Ryan
```

### Roles and Responsibilities

* **Core Systems Engineer (Hovan Hodges):**  
  Responsible for core library architecture, generic package design ([`src/beacon.ads`](../src/beacon.ads), [`src/beacon-topic.ads`](../src/beacon-topic.ads), [`src/beacon-queue.ads`](../src/beacon-queue.ads)), protected object synchronization primitives, and SPARK Silver proof contracts.
* **Network Systems Engineer (Praise Jibunor):**  
  Responsible for network transport architecture ([`src/net/beacon-wire.ads`](../src/net/beacon-wire.ads), [`src/net/beacon-transport-udp.adb`](../src/net/beacon-transport-udp.adb), [`src/net/beacon-bridge.ads`](../src/net/beacon-bridge.ads)), IEEE 802.3 CRC-32 integrity validation, representation clause framing, and serial stream bridges.
* **Security & Validation Engineer (Ryan Tomasko):**  
  Responsible for end-to-end software verification, validation, and security hardening: authoring automated Ada unit test executables and property test suites ([`tests/src/topic_tests.adb`](../tests/src/topic_tests.adb), [`tests/src/wire_tests.adb`](../tests/src/wire_tests.adb)), executing multi-task concurrency soak stress tests, enforcing post-initialization publisher registry lockdown, managing embedded zero-heap memory profiling (`gnatmem`), validating queue barrier invariants, and maintaining headless cross-platform CI/CD verification workflows ([`.github/workflows/ci.yml`](../.github/workflows/ci.yml)).

---

## Appendices

### Appendix A: Functional Requirements Matrix

**Authors:** Hovan Hodges, Ryan Tomasko, Praise Jibunor  
**Course:** STG-455: Capstone Project I — Grand Canyon University  
**Instructor:** Professor Dwight Farris  
**Date:** October 18, 2026  

| Functional Requirement | Relationship to Customer Feedback | Relationship to Industry Standard(s) | How Will the Functional Requirement Be Measured? |
| :--- | :--- | :--- | :--- |
| **Frame Integrity Validation (CRC-32)** | Required for data corruption validation on untrusted physical links | IEEE 802.3 Cyclic Redundancy Check (Clause 3.2.9) | False bit-flipping error injection unit test suite |
| **Type Safety at Public API** | Zero untyped raw memory buffers sent to application subscribers | OMG DDS v1.4 (§7.1.3 DCPS model) | Compiler rejection when attempting to pass untyped memory buffers |
| **Single Publisher Enforcement** | Ensure single-writer ownership per topic instantiation to avoid race conditions | OMG DDS QoS Ownership Policy | Unit test asserting compile or runtime failure on multiple publisher creation |
| **Blocking on Full Reliable Queue** | Ensure zero data loss (`Dropped = 0`) to critical reliable subscribers | OMG DDS QoS Reliability Policy | Verifying that `Dropped = 0` invariant holds when saturated queue blocks publisher |
| **Bounded FIFO Ring Buffer for Queues** | Ensure deterministic sequential delivery without unbounded memory growth | ISO/IEC 8652 Jorvik Profile & SPARK | GNATprove SPARK Silver formal mathematical proof of buffer index boundaries |

**Deferred requirement (11/06/2026): Configurable `Try_Publish` delivery policy** (FR-08 in the Design Review 1 deck). Stakeholder feedback asked for a choice between partial delivery and all-or-nothing delivery. Beacon currently provides partial delivery only. All-or-nothing cannot be made atomic across the per-subscriber protected queues without a publisher-side lock, so it needs its own design note. The requirement is deferred to Spring 2027 and will be scheduled when Phase 6 is re-planned at the end of the fall semester.

**Update (12/08/2026):** At the 11/20 stakeholder meeting, Olivier Henley recommended making this a property of the topic, as in DDS, rather than a parameter of `Try_Publish`. The table of policies, delivery modes and publish forms in [`ARCHITECTURE.md`](../ARCHITECTURE.md) now defines all-or-nothing delivery for `Publish`, `Try_Publish` and `Timed_Publish`, and Task 6.D in the [Work Breakdown Structure](WORK_BREAKDOWN_STRUCTURE.md) builds it in Spring 2027. The table's design avoids the publisher-side lock named above by relying on the one-writer rule: subscribers only remove messages, so a queue that has room keeps it until the writer pushes, and checking every queue before pushing to all needs no lock across them. Task 6.D must confirm this in code and tests.

---

### Appendix B: References

* Consultative Committee for Space Data Systems. (2014). *Spacecraft onboard interface services — Subnetwork packet service* (CCSDS Standard No. 851.0-M-1). CCSDS. https://public.ccsds.org/Pubs/851x0m1.pdf
* Institute of Electrical and Electronics Engineers. (2022). *IEEE standard for Ethernet: Clause 3.2.9 Frame check sequence (FCS) field* (IEEE Std 802.3-2022). IEEE. https://doi.org/10.1109/IEEESTD.2022.9844436
* International Organization for Standardization, & International Electrotechnical Commission. (2023). *Information technology — Programming languages — Ada: Annex D.13 The Jorvik profile* (ISO/IEC Standard No. 8652:2023). ISO. https://www.iso.org/standard/83621.html
* National Aeronautics and Space Administration. (2020). *Core Flight Executive (cFE) application programmer’s interface* (Version 6.7). Goddard Space Flight Center. https://github.com/nasa/cFE
* Object Management Group. (2015a). *Data Distribution Service (DDS) specification* (Version 1.4, OMG Document No. formal/2015-04-10). OMG. https://www.omg.org/spec/DDS/1.4/
* Object Management Group. (2015b). *Data Distribution Service (DDS) specification: Clause 2.2.3 Quality of Service (QoS) policies* (Version 1.4, OMG Document No. formal/2015-04-10). OMG. https://www.omg.org/spec/DDS/1.4/
* Postel, J. (1980). *User Datagram Protocol* (RFC No. 768). Internet Engineering Task Force. https://doi.org/10.17487/RFC0768
* The Open Group. (2020). *Future Airborne Capability Environment (FACE™) technical standard, edition 3.1*. The Open Group. https://www.opengroup.org/face

---

### Appendix C: Industry Standards Alignment

| Industry Standard | Standard Description | How the Industry Standard Applies to Beacon |
| :--- | :--- | :--- |
| **ISO/IEC 8652 (Jorvik Profile)** | Ada programming language standard governing deterministic real-time embedded systems. | Beacon uses Ada 2022 as its core language; protected objects use the Ceiling Priority Protocol to prevent unbounded priority inversion, targeting Jorvik profile compliance (audited in Task 3.4). |
| **IEEE 802.3 Cyclic Redundancy Check** | CRC-32 polynomial (`0xEDB88320`) used for network transmission integrity verification. | Beacon calculates and verifies CRC-32 checksums over each wire frame (the packed 14-byte header with its checksum field zeroed, plus the payload) before delivering payloads to subscribers. |
| **UDP (RFC 768)** | Connectionless transport protocol standard for low-latency datagram delivery. | Beacon's network transport backend uses UDP datagrams to transport framed messages between isolated OS desktop processes. |
| **IP Multicast (RFC 1112)** | Standard for one-to-many datagram transmission across local network segments. | Beacon utilizes IP multicast so that a single publisher dispatch efficiently reaches multiple distributed subscribers simultaneously. |
| **The Open Group FACE (Transport Services Segment)** | US DoD standard decoupling typed business logic components from underlying transports (UDP, shared memory, bus). | Beacon mirrors the FACE TSS architecture by using compile-time typed generic topics, enforcing deterministic bounded queues with explicit delivery modes, and isolating network I/O in transparent bridge tasks. |
| **Spaceflight (CCSDS SOIS & NASA cFE Software Bus)** | Flight software standards defining deterministic pub-sub onboard buses for routing spacecraft telemetry. | Beacon improves upon traditional C-based flight buses by replacing untyped byte buffers with compile-time generic Ada types (`Telemetry.Reading`), while preserving spaceflight-grade bounded protected queues, drop-oldest semantics, and UDP desktop simulation bridges. |
