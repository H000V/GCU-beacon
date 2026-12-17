# Task 4.6 Verification Report: Headless Cross-Process CI Verification

**Course:** STG-455: Capstone Project I — Grand Canyon University  
**Project:** Beacon: Typed Publish-Subscribe Messaging Library in Ada  
**Task Identifier:** Task 4.6 (Phase 4: Wire Protocol & UDP Prototype)  
**Lead Engineer:** Hovan Hodges (Core Systems Engineer)  
**Reporting Date:** Week 15 (December 16, 2026)  
**Status:** **Completed**, four days before the planned 12/20. Both CI jobs [passed on their first run](https://github.com/H000V/GCU-beacon/actions/runs/49903106998).

---

## 1. Summary

[`demo/cross_process_test.sh`](../demo/cross_process_test.sh) runs `net_publisher` and `net_subscriber` as two OS processes over UDP multicast and checks their exit status. [`ci.yml`](../.github/workflows/ci.yml) runs it on Ubuntu, in place of the old `grep` on the demo's output, and in a new Windows job.

| Item | Value |
| :--- | :--- |
| Cases | 5, all as expected on Windows, in about 15 s |
| First CI run (commit `9a1af38`) | All 5 cases as expected on Ubuntu and on Windows |
| Repeat runs of the clean case | 210 of 210: 150 on an idle machine, 60 with all 12 cores busy |
| Seeded bugs caught by the script or the unit tests | 9 of 9 (§4) |

## 2. Decisions (12/16/2026)

| # | Question | Decision |
| :-: | :--- | :--- |
| 1 | What counts as a pass? | Every loss and error counter is 0, and every reading from 1 to the expected count arrived. |
| 2 | Who decides? | The programs, by exit status. The script only starts them and compares. |
| 3 | Where does it run? | Ubuntu and Windows. |
| 4 | What if a frame is lost? | The run fails at once. There is no retry. |

Decision 1 changes the 11/06 review note, which asked for counters and not a fixed total. Counters alone also pass when nothing arrives. The note's reason was the startup race, and the `Start` command from Task 4.5 removes it.

## 3. Cases

| Case | Subscriber must exit | Publisher must exit |
| :--- | :-: | :-: |
| Clean run, subscriber started first | 0 | 0 |
| Clean run, publisher started first | 0 | 0 |
| Every 10th frame lost, and the subscriber told so: 180 readings, 19 gaps | 0 | 0 |
| Every 10th frame lost, and the subscriber not told | **2** | 0 |
| No publisher | **2** | not run |

The last two must fail, which shows that the checks can fail. Status 2 means a failed check. A crash exits with 1 and a hang with 124, so neither can pass for the failure that is expected.

## 4. Does It Catch Bugs? (Mutation Check)

Nine bugs were seeded one at a time into a scratch copy, each with a clean rebuild. The unchanged control passed.

| Seeded bug | Unit tests | Cross-process test |
| :--- | :--- | :--- |
| `Egress_Drops` always 0 | Caught (`bridge_tests`) | Not caught: no case overflows the egress queue |
| `Lossy` drops one frame late | Caught (`bridge_tests`) | Caught |
| `Lossy` does not count its losses | Caught (`bridge_tests`) | Not caught: the count is only printed |
| Ingress never counts a gap | Caught (`bridge_tests`) | Caught |
| Publisher does not wait for `Start` | Not covered | Caught |
| Both topics on one port | Not covered | Caught |
| Subscriber does not check the total | Not covered | Caught, by the "no publisher" case |
| Subscriber never sends `Stop` | Not covered | Caught |
| `Start` and `Stop` swapped when decoded | Caught (`codec_tests`) | Caught |

## 5. Limits

* **Three CI runs so far,** all passed on Ubuntu and Windows. One lost reading fails the run. On the Windows development machine this test began to fail often after `v0.2.0-udp`, because the demo's queue was too small for slow multicast sends. The queue is now larger; see [`TASK_4_5_VERIFICATION_REPORT.md`](TASK_4_5_VERIFICATION_REPORT.md) §5.
* **One machine.** Both processes run on the same host, so this says nothing about loss on a real network.
* **The Windows job covers the network code only.** The core, Jorvik and SPARK checks stay on Linux.

## 6. Reproducing

```
cd demo
alr -n build
bash cross_process_test.sh          (Git Bash on Windows)
```
