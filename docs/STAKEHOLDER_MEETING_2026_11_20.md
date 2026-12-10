# Stakeholder Meeting: Olivier Henley, 11/20/2026

| | |
| :--- | :--- |
| **Date** | Friday, 11/20/2026, about 43 minutes |
| **Stakeholder** | Olivier Henley (AdaCore GAP) |
| **Attendees** | Beacon team |
| **Source** | Meeting recording, transcribed locally with Whisper |

**About these notes.** The recording starts partway through Olivier's answer to a question about a stalled publisher, so that question is not captured. The transcript has no speaker labels, so lines are attributed only to "Olivier" or "the team." Several silent stretches of 1 to 3 minutes are where Olivier was checking answers with his AI assistant.

---

## 1. A stuck Reliable subscriber stalls the publisher

- **This is the design, not a bug.** A stalled publisher is a visible sign of a broken reader. A publisher that cannot afford to stall should use `Try_Publish`, which bridge ingress already does.
- **Add one feature, `Timed_Publish`.** It is a timed entry call on `Push`. It goes in `Beacon.Topic.Timed` next to `Timed_Receive` (added in Week 8), because Jorvik forbids `select`.
  - Use **one absolute deadline for the whole fan-out**, not a timeout per subscriber.
  - When the deadline passes, the entry call is cancelled and nothing is queued for that subscriber. The result is the same as `Try_Publish` today: the others get the message and `Delivered = False`.
  - It should follow whatever the team decides for Open Decision 1 (partial delivery vs. all-or-nothing).
- **Keep watchdogs out of the library.** A watchdog task can detect a stuck publisher but cannot free it without `abort` or opening the barrier and discarding the message. Discarding means deciding the reader is dead and letting Reliable drop a message, which is application policy and would quietly break the `Dropped = 0` promise.
- **Under Jorvik there is no `Timed_Publish`.** The pattern is a periodic publisher task that calls `Try_Publish` each period and counts consecutive failures. The period acts as the timeout.
- **Two cheap additions:**
  1. **Two-pass fan-out in `Publish`.** First pass: non-blocking push to every subscriber. Second pass: wait until the deadline, only on the subscribers that were full. Healthy subscribers then get the message even when an earlier one is stuck. This removes the "keep Reliable subscribers first" caveat in `ARCHITECTURE.md`, and per-subscriber order is unchanged because there is one writer.
  2. **A `Skipped` counter per subscriber.** Today a skip is reported only to the publisher as `Delivered = False`, with no record of which subscriber missed the message. A counter lets applications write their own watchdog policy and lets tests assert on it.
- **Do not auto-remove dead subscribers.** The registry is locked after the first publish, and that lockdown is what makes walking the table without a lock safe.

**Summary from Olivier:** blocking is the contract, `Try_Publish` is the escape hatch that exists today, and `Timed_Publish` (one deadline, in the timed package) is the one new feature. A watchdog is something an application builds on top of `Try_Publish` and the counter.

## 2. "Equilibrium" systems (the drone example)

- The team raised the case of a system whose parts depend on each other, such as a drone whose four motors must all get an update or none should. A fan-out that skips one subscriber would leave the system unbalanced. This is why the team originally wanted publish to be all-or-nothing, so a developer could not pick the wrong publish function for such a system.
- Olivier's answer, which he later confirmed is how DDS is organized: **the library provides the mechanisms, and the application chooses the QoS policy.** The policy is a property of the **topic**, not of a subscriber. An "equilibrium" topic tells Beacon to arrange its internal mechanisms (the walk, blocking, trying) to give all-or-nothing delivery.
- The team said supporting both partial and all-or-nothing delivery would not be too complex.
- Olivier framed this as architecture work rather than coding: each time a policy is added, check whether the current architecture can implement it cleanly.

## 3. Reliable egress over UDP: no

- **Beacon does not provide reliable egress over UDP.** Reliable stops at the bridge; the wire is best-effort by nature.
- UDP has no feedback channel, so doing this properly means rebuilding much of TCP:
  - sequence numbers
  - a writer history cache that keeps sent messages until every known reader acknowledges them
  - heartbeats from the writer and ACK/NACK from readers
  - retransmission of missing messages from the history cache
  - blocking the writer when the cache is full, up to a maximum blocking time
  - liveness: a reader that stops acknowledging is declared dead after a timeout and dropped
- That is a protocol with state on both sides, timers, and a reverse channel. **It is a project of its own**, and the architecture rules it out for this year.
- Olivier is fine with the team attempting it as a **stretch goal** if the proposal's scope is finished this semester.

## 4. Adding subscribers after the first publish

- The team asked whether the topic should always be locked after initialization (the seed repository's design rule, which the team now enforces) or allow new subscribers after the first publish.
- The target is bare-metal microcontrollers with no Linux and no open-ended heap. Some dynamic behavior is acceptable if it is **bounded**: reserve a maximum statically, for example 100 slots, use 4 at startup, and up to 96 more can be added later, but no more.
- If dynamic registration is allowed:
  - The registry becomes a **protected object** that only handles add and delete. Access never blocks, and this is legal under Jorvik, so it works on bare metal.
  - The fan-out walk must stay **outside** the protected object, because a protected object must never block. The walk takes a snapshot of the count through a protected function, then calls `Push` on slots 1 to count with no lock held.
- **The catch is delete.** With index handles, a reused slot can be hit by a stale handle that still refers to the deleted subscriber. Avoiding that needs generation counters or a rule that slots are never reused.
- The current frozen-registry design follows ARINC 653 and avionics practice. Olivier noted ARINC 653 dates from 1996: an industry decision is not automatically the best one. Fully dynamic pub-sub systems, on the other hand, cannot guarantee high integrity. The goal is a middle ground that stays safe and predictable.
- **"Choose your battles."** Build the simple version first, write it cleanly enough that generation counters could be added later, and have a plan for where they would go without building them yet. Do not open too many "construction sites" at once: finish and close one before starting the next.

## 5. Progress check

- Olivier has not looked closely at the code but said the team's questions show it knows the subject. He declined to compare the team with the other Beacon teams.
- He asked whether the team enjoys the project and is learning; the team said yes.
- The teammate focused on cybersecurity said they will contribute more near the end, when security work begins. Olivier said the project's concerns are worth studying to grow technical skills whatever direction each member takes.
- The team mentioned the two Raspberry Pis ordered through GCU for network and stress testing, and invited Olivier to suggest demo ideas (for example, an equilibrium system).

## 6. Closing directive

Olivier will send excerpts from the discussion he had with his assistant. The direction:

> Two policies, two delivery modes, three publish forms. Do not build a "QoS zoo."

The user picks one of each, and every combination must have a defined meaning. **The team should write the 2×2×3 table and describe every cell in words.** The team agreed to add it to `ARCHITECTURE.md`.

The note-taker's reading of the three axes (to confirm against Olivier's excerpts):

| Axis | Options |
| :--- | :--- |
| Policy (per topic) | Partial delivery, All-or-nothing |
| Delivery mode (per subscriber) | `Reliable`, `Best_Effort` |
| Publish form | `Publish`, `Try_Publish`, `Timed_Publish` |

---

## Action Items

- [ ] Add `Timed_Publish` in `Beacon.Topic.Timed`, with one absolute deadline for the whole fan-out *(Spring 2027: Task 6.C, added 12/08/2026)*
- [ ] Add two-pass fan-out to `Publish`, then remove the subscriber-order caveat from `ARCHITECTURE.md` *(Spring 2027: Task 6.A, added 12/08/2026)*
- [ ] Add a `Skipped` counter per subscriber *(Spring 2027: Task 6.B, added 12/08/2026)*
- [ ] Settle Open Decision 1 by making partial vs. all-or-nothing a **topic-level** policy *(Spring 2027: Task 6.D, added 12/08/2026)*
- [x] Write the 2×2×3 policy / delivery mode / publish form table in `ARCHITECTURE.md`, with every cell described *(done 12/08/2026: "Policies, delivery modes and publish forms")*
- [x] Document the Jorvik watchdog pattern (periodic `Try_Publish` plus a consecutive-failure count) and keep watchdogs out of the library *(done 12/08/2026: "Stuck subscribers and watchdogs" in `ARCHITECTURE.md`)*
- [ ] Optional: a bounded dynamic registry, only with a non-blocking protected object and generation counters (or no slot reuse); otherwise keep the registry frozen and design for extension later
- [ ] Optional stretch goal: reliable egress over UDP, only if the main scope is finished early
- [ ] Waiting on Olivier: excerpts from his assistant discussion
- [ ] Open: a demo idea for the Raspberry Pi testbed
