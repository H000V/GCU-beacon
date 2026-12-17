# Task 4.5 Verification Report: Cross-Process UDP Publish-Receive

**Course:** STG-455: Capstone Project I — Grand Canyon University  
**Project:** Beacon: Typed Publish-Subscribe Messaging Library in Ada  
**Task Identifier:** Task 4.5 (Phase 4: Wire Protocol & UDP Prototype)  
**Lead Engineer:** Hovan Hodges (Core Systems Engineer)  
**Reporting Date:** Week 15 (December 16, 2026)  
**Status:** **Completed**, three days after the planned 12/13. Tested on Windows, and [CI passed](https://github.com/H000V/GCU-beacon/actions/runs/49903106998) on Ubuntu and Windows.

---

## 1. Summary

Two programs in separate OS processes now exchange typed messages in both directions over UDP multicast. [`net_publisher`](../demo/src/net_publisher.adb) sends temperature readings. [`net_subscriber`](../demo/src/net_subscriber.adb) sends `Start` and `Stop` commands back. Each program checks its own run and reports the result in its exit status. [`net_demo.ads`](../demo/src/net_demo.ads) holds what the two agree on.

| Item | Value |
| :--- | :--- |
| Repeat runs, 200 readings each | 210 of 210 clean: 150 on an idle machine, 60 with all 12 cores busy |
| Publishing rate on Windows, idle machine | 956 to 992 readings per second in three runs; about 64 before this task (§3) |
| `bridge_tests` checks | 75, all pass (61 before) |
| `codec_tests` | 6 new checks for `Command`, all pass |

## 2. Decisions (12/16/2026)

| # | Question | Decision |
| :-: | :--- | :--- |
| 1 | The task asks for bidirectional flow. What goes back? | `Command` messages. The subscriber repeats `Start` every 100 ms until a reading arrives, then sends `Stop` at the end. |
| 2 | How do two topics share the network? | One port per topic: readings on port N, commands on N + 1. |
| 3 | How is loss before the wire handled? | The demo keeps a `Best_Effort` egress. `Beacon.Bridge` gains `Egress_Drops`. |
| 4 | Where does simulated packet loss live? | In the library: `Beacon.Transport.Lossy` wraps any transport and loses every Nth frame. |

Smaller choices: the publisher exits with a failure if no `Start` comes within 30 s; `Stop` is sent three times, because nothing acknowledges it; a `Stop` in mid-stream ends the readings early and is not a failure; `Command_Kind` uses 1 to 3 on the wire, so a zeroed payload is refused.

## 3. Findings

* **A gap counter cannot see every loss.** Measured on the old demo: with no publisher at all, the subscriber reported 0 gaps and exited with status 0. Started 0.3 s late, it received 127 of 200 readings, also with 0 gaps. `Sequence_Gaps` sees only a loss between two frames that arrive. The subscriber now compares the total with the number it was told to expect.
* **A full egress queue lost messages without a trace.** Egress numbers a message when it takes it from its queue, so a message dropped in that queue leaves no gap. `Egress_Drops` shows it. The "egress drops" test stalls the transport, counts exactly 6 drops, and confirms that the frames sent afterwards have no gap.
* **A multicast socket hears its own process.** In a probe, a socket received all 50 of the 50 frames it sent. This is the reason for decision 2.
* **The publisher was not running at 1 kHz on Windows.** A `delay` of 1 ms lasts a full 15.6 ms timer tick, so it sent about 64 readings per second, below the 200 that FR-10 asks for. It now follows absolute times and sends the readings missed in a tick together, at most about 16 at once. The egress queue held 32, which proved too few; see §5.

## 4. Tests

| What | Where |
| :--- | :--- |
| `Lossy` drops frames N, 2N, 3N and only those; 0 and 1 as the two extremes | [`bridge_tests`](../tests/src/bridge_tests.adb), "Beacon.Transport.Lossy" |
| Bridge over `Lossy`: 50 messages, 5 lost, 4 gaps, because the last loss has nothing after it | [`bridge_tests`](../tests/src/bridge_tests.adb), "over a lossy transport" |
| `Egress_Drops` with a stalled transport | [`bridge_tests`](../tests/src/bridge_tests.adb), "egress drops" |
| `Command` layout, round trips, refused values and lengths | [`codec_tests`](../demo/src/codec_tests.adb), "Command" |
| The two programs together | [`demo/`](../demo/src), by hand for this task; automated in Task 4.6 |

## 5. Limits

* **The 210 repeat runs were too kind (found later on 12/16, after `v0.2.0-udp`).** On the same Windows machine, the released demo then failed 20 of 65 clean runs. One multicast send took about 0.4 ms, and a burst of 16 up to 30 ms, so the publisher's queue of 32 readings overflowed and lost up to 45 in a run. `Egress_Drops` reported the losses. With a queue of 128 the demo passed 65 of 65 runs, alternated with the failing version. Both versions passed 25 of 25 with all 12 cores busy, so the stalls come when the machine is nearly idle. Why the first 150 idle runs had none is not known.
* **One machine only.** Nothing here was run between two hosts. Loss on a real network is measured in the spring.
* **macOS was not run.** Linux was tested only in CI, where the cross-process test ran once; the 210 repeat runs are Windows only.
* **One subscriber at a time.** A second `net_subscriber` would be a second writer on the command topic.
* **Commands are not acknowledged.** `Start` is repeated until it works and `Stop` is sent three times. That is enough for a demo and is not a reliable protocol.

## 6. Reproducing

```
cd demo
alr -n build
./bin/net_subscriber 239.255.0.1 5000 30 200        (first terminal)
./bin/net_publisher 239.255.0.1 5000 200            (second terminal)

./bin/net_subscriber 239.255.0.1 5000 30 200 10     (every 10th frame lost, and expected)
./bin/net_publisher 239.255.0.1 5000 200 10
```

If `alr` reports that `beacon.gpr` was not found, delete `alire/alire.lock` in that crate and build again. A timed-out dependency solve left a bad lock file once on Windows.
