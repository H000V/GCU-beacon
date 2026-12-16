# Task 4.4 Verification Report: Bridge Egress & Ingress Task Integration

**Course:** STG-455: Capstone Project I — Grand Canyon University  
**Project:** Beacon: Typed Publish-Subscribe Messaging Library in Ada  
**Task Identifier:** Task 4.4 (Phase 4: Wire Protocol & UDP Prototype)  
**Lead Engineer:** Ryan Tomasko (Security & Validation Engineer)  
**Reporting Date:** Week 15 (December 15, 2026)  
**Status:** **Completed on Windows**, two days after the planned 12/13. The Linux CI workflow has not yet run on this change.

---

## 1. Summary

Task 4.4 fixes the 11/06 code-review findings in [`src/net/beacon-bridge.adb`](../src/net/beacon-bridge.adb). The registration race was already fixed in Task 3.7. The fixes are tested over the in-memory loopback from Task 4.2b, without sockets.

| Item | Value |
| :--- | :--- |
| `bridge_tests` checks | 61, all pass |
| Repeat runs of `bridge_tests` | 50 of 50 pass |
| Seeded bugs caught | 10 of 12; the other two do not change what a caller can observe (§4) |
| UDP demo, two processes on one Windows host | 3 of 3 runs: 200 of 200 readings, 0 rejected, 0 gaps, both processes exit |
| Other suites on the same build | `queue_tests`, `queue_property_tests`, `topic_tests`, `topic_timed_tests`, `topic_soak_tests`, `wire_tests`, `codec_tests`, `inproc_demo`, `jorvik_check`: all pass |

## 2. Decisions (12/15/2026)

| # | Question | Decision |
| :-: | :--- | :--- |
| 1 | The 11/06 decision keeps the egress task draining after `Stop`, but an Ada program cannot exit while a task runs. How does it end? | `Stop` drains, as decided. A new `Shutdown` ends the task, after the last `Publish`. |
| 2 | What happens after the transport or a codec raises? | The failure is counted and costs one message; the task continues. Ingress waits 100 ms after a failed `Receive`. |
| 3 | Does `Stop` wait? | Yes, until neither task will use the transport again, so the caller can close it next. |

Smaller choices: `Egress_Mode` defaults to `Best_Effort`, so an ingress-only bridge need not name it; each direction starts once and a stopped bridge cannot restart; a message that fails to send still uses its sequence number, so the receiver sees a gap.

## 3. Review Items and Tests

| Review item (11/06) | Fix | Test section in [`bridge_tests`](../tests/src/bridge_tests.adb) |
| :--- | :--- | :--- |
| Use after free, or a blocked publisher, after `Stop` | Subscriber declared in the bridge package; egress drains until `Shutdown`; `Mode` is a generic formal | "Stop and Shutdown": 100 `Publish` calls into a stopped Reliable egress with a queue of 4 do not block, and none is sent |
| Tasks die silently | Handlers around each message and each `Receive`; `Egress_Failures`, `Ingress_Failures` | "egress failures", "ingress failures": faults in `Serialize`, `Send`, `Receive` and `Deserialize`, with later messages still delivered |
| Lost ingress messages not counted | `Ingress_Drops` | "ingress drops": ten frames into a Reliable queue of 4, exactly 6 counted |
| No guard on a second start | Preconditions, checked in every build | "start guards": second start, and start after `Stop` |
| `Rejected` and `Gaps` can overflow | Every counter saturates through one function | By inspection only (§5) |
| Egress polls every 1 ms | Blocks on the timed `Receive` of `Beacon.Topic.Timed` | Existing egress and round-trip tests |
| *(decision 3)* Transport closed while in use | `Stop` waits | "Stop and Shutdown": ingress has left `Receive` when `Stop` returns, and never calls it again |

## 4. Does the Suite Catch Bugs? (Mutation Check)

Twelve bugs were seeded one at a time into a scratch copy of the bridge, each with a clean rebuild.

| Mutant | Seeded bug | Result |
| :-: | :--- | :--- |
| M1 | Egress ends at `Stop` instead of draining | Caught: the publisher blocks and the watchdog fails the run |
| M2 | Egress failure ends the task | Caught |
| M3 | `Receive` failure ends the task | Caught |
| M4 | Ingress drop not counted | Caught |
| M5 | `not Egress_Started` removed from `Start_Egress` | **Not caught.** The second start still raises `Assertion_Error`, from `Create_Subscriber`, because the subscriber is already registered |
| M6 | `Stop` does not wait | Caught |
| M7 | A failed message does not use its sequence number | Caught |
| M8 | No pause after a failed `Receive` | Caught |
| M9 | Egress does not look at `Stop` again after its wait | **Not caught.** One more message can be sent, but only before `Stop` returns, which the contract allows |
| M10 | The drain sends instead of discarding | Caught |
| M11 | `Deserialize` failure ends the task | Caught |
| M12 | Start allowed after `Stop` | Caught |

## 5. Limits

* **Windows only so far.** Linux runs in CI when this is pushed. macOS was not run.
* **Saturation was not run.** Reaching 2³¹ − 1 events takes too long for a test. All five counters use the same one-line function.
* **The use-after-free was not reproduced.** The fix removes the cause: the subscriber no longer lives in the task. The test covers the blocked-publisher half.
* **`Stop` can wait longer than 100 ms** if `Send` blocks, because it waits for the call in progress.
* **A missing `Shutdown` is not detected.** The program hangs at exit. The contract in [`beacon-bridge.ads`](../src/net/beacon-bridge.ads) says so.

## 6. Reproducing

```
cd tests
alr -n build
./bin/bridge_tests
cd ../demo
alr -n build
./bin/net_subscriber 239.255.0.1 5000 4      (first terminal)
./bin/net_publisher 239.255.0.1 5000 200     (second terminal)
```

If the binder reports that `beacon-bridge.adb` "must be recompiled", delete `lib/` and `obj/` in the repository root and build again. An old library archive caused this once on Windows.

## 7. Successor Hand-off

* **Task 4.5 (Hovan Hodges):** the bridge interface has changed. Pass `Egress_Mode` to the instantiation, call `Start_Egress (Net'Access)`, and call `Shutdown` before the program ends. [`net_publisher.adb`](../demo/src/net_publisher.adb) shows it. An ingress-only program needs only `Stop`.
* **Task 4.6 (Hovan Hodges):** CI can now assert on `Sequence_Gaps`, `Rejected_Frames`, `Ingress_Drops` and `Ingress_Failures`. `net_subscriber` prints only the first two today.
