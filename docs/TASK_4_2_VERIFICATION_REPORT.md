# Task 4.2 Verification Report: Wire Framing & CRC-32 Unit Test Suite

**Course:** STG-455: Capstone Project I — Grand Canyon University  
**Project:** Beacon: Typed Publish-Subscribe Messaging Library in Ada  
**Task Identifier:** Task 4.2 (Phase 4: Wire Protocol & UDP Prototype)  
**Lead Engineer:** Ryan Tomasko (Security & Validation Engineer)  
**Reporting Date:** Week 13 (December 2, 2026)  
**Status:** **Completed**, within the rescheduled window (Nov 30 – Dec 06, after the 11/30 Thanksgiving schedule change). Both suites pass against Task 4.1's alignment fix (§5).

---

## 1. Summary

Task 4.2 turns [`tests/src/wire_tests.adb`](../tests/src/wire_tests.adb) from a 10-check smoke test into a suite that pins down the frame layout, the CRC-32, and every way `Decode` can refuse a frame. A new suite, [`demo/src/codec_tests.adb`](../demo/src/codec_tests.adb), covers `Telemetry.Codecs`. Both run in CI on every push.

| Item | Value |
| :--- | :--- |
| `wire_tests` checks | 44 (was 10) |
| `codec_tests` checks | 23 (new) |
| Single-bit flips decoded | 8,448 per run (144 on a 4-byte-payload frame, 8,304 on a 1,024-byte one) |
| Flips accepted as `Ok` | **0**; each one gets the expected status, not just "not Ok" |
| CRC-32 vectors | 6, cross-checked against Python `zlib.crc32` |
| Code-review items (11/06) covered | 5 of 5 (§4) |
| Seeded bugs caught | 6 of 6 (§6) |
| Result (on `main` with Task 4.1, commit `1275bed`) | `wire_tests` and `codec_tests`: `all passed` |
| Other suites on the same build | `queue_tests`, `queue_property_tests`, `topic_tests`, `topic_timed_tests`, `bridge_tests`, `inproc_demo`: all pass |

## 2. `wire_tests` Checks

| Section | What is checked |
| :--- | :--- |
| Layout and packing | `Header'Size = 112`; `Header'Alignment = 1`; field `'Position`s are 0, 2, 4, 8, 10; an encoded frame with Topic 16#0102#, Sequence 16#03040506#, Length 16#0123# has each field big-endian at its offset; the payload starts at byte 14; the stored checksum equals the CRC of the frame with bytes 10..13 zeroed; `Encode` zeroes the unused tail of `Frame`. |
| CRC-32 vectors | Empty → 0; `"a"` → 16#E8B7BE43#; `"123456789"` → 16#CBF43926#; `"The quick brown fox jumps over the lazy dog"` → 16#414FA339#; 32 × 16#00# → 16#190A55AD#; 32 × 16#FF# → 16#FF6CAB0B#; a slice not starting at 1 gives the same CRC. |
| Round trips | Payloads of 4, 0, 1 and exactly `Max_Payload` (1,024) bytes; Topic and Sequence at 0 and at `'Last` (65,535 and 2³²−1); `Decode` leaves `Frame` unchanged. |
| Rejection | `Too_Short` for 13 bytes and for an empty datagram; `Bad_Length` for a truncated frame, one trailing byte, and a datagram padded to `Max_Frame`; `Bad_Magic` for a wrong and a zero magic **with a valid checksum**, so only the magic is wrong; `Bad_Length` for `Length` fields of 1,025 and 65,535 in a datagram whose size agrees with them, so only the range check can catch them; `Bad_Checksum` for a flipped payload byte and a zeroed checksum field. Every failure also clears `Topic`, `Sequence` and `Payload_Last`. |
| Single-bit flips | Every bit of every byte of two frames is flipped in turn. A flip in the magic must give `Bad_Magic`, in the length `Bad_Length`, and anywhere else (topic, sequence, checksum, payload) `Bad_Checksum`. |
| Odd offsets | Encode into, and decode from, a frame slice starting at index 2 and 3 of a larger buffer, into a payload buffer whose `'First` is 12 or 13. The bytes before the frame are untouched, and the same bytes copied to an aligned buffer decode the same. |

## 3. `codec_tests` Checks

| Section | What is checked |
| :--- | :--- |
| Layout | `Reading'Size = Reading_Bytes × 8`; `Reading'Alignment = 1`; for a known reading, Sensor at byte 0, Sequence big-endian at bytes 1..4, Temperature as IEEE 754 single, big-endian, at bytes 5..8 (−2.5 → 16#C0200000#). |
| Round trips | Known reading; all zero; Sensor and Sequence at `'Last` with 1.0E30; `−Float'Model_Small`; `Float'Last`; buffers starting at index 2, 3 and 8; the full path `Serialize_Reading` → `Wire.Encode` → `Wire.Decode` → `Deserialize_Reading`. |
| Rejection | Buffers of 8, 10 and 0 bytes; Sequence −1 and 16#80000000# (outside `Natural`); Temperature quiet NaN, signalling NaN, +Inf and −Inf. Each gives `Valid = False` and the zero default `Msg`. |

The four float and two sequence cases confirm that GNAT's `'Valid_Scalars` refuses non-finite floats and negative `Natural`s here, which is what `Deserialize_Reading` relies on.

## 4. Code-Review Items (11/06/2026)

| Review item | Test |
| :--- | :--- |
| `Bad_Magic` | "wrong magic, valid checksum", "zero magic" |
| Trailing bytes past `Length` → `Bad_Length` | "one trailing byte past Length", "datagram padded to Max_Frame" |
| Payload of exactly `Max_Payload`; `Length` above 1,024 | "payload of exactly Max_Payload (1024) bytes"; "Length field 1025", "Length field 65535" |
| Frame slice at an odd index (guards Task 4.1) | "frames at odd offsets" section, plus `Header'Alignment = 1` (§5) |
| `Telemetry.Codecs` round trip; `'Valid_Scalars` rejection | `codec_tests` round-trip and rejection sections |

## 5. Task 4.1 Dependency

Task 4.1 (Praise Jibunor, commit `1275bed`) gave `Beacon.Wire.Header` and `Telemetry.Reading` `Alignment => 1` and added `pragma Compile_Time_Error` checks on their size and alignment. Before that, `Header'Alignment` was 4. On x86 an unaligned overlay works anyway, so the odd-offset round trips pass with or without the fix and cannot guard it by themselves.

This suite was first written before Task 4.1 landed. It asserted `Header'Alignment = 1` and failed that one check, as agreed on 12/02/2026. The fix was also applied in a scratch build then: both suites passed and `Header'Size` stayed 112. After rebasing onto `main` with Task 4.1, both suites pass with no changes to `src/`.

The runtime checks overlap with Task 4.1's compile-time ones on purpose. The pragmas stop the build; the tests also check the byte positions and the behavior at odd offsets, which the pragmas do not.

**Finding:** before Task 4.1, `Telemetry.Reading'Alignment` was already 1 without a clause, because its fields sit at odd byte offsets. Task 4.1's explicit clause makes that a requirement instead of an accident.

## 6. Does the Suite Catch Bugs? (Mutation Check)

Six bugs were seeded one at a time into [`src/net/beacon-wire.adb`](../src/net/beacon-wire.adb), each with a rebuild of `wire_tests`. The file was restored afterwards. This was run before the rebase onto Task 4.1, which did not change `beacon-wire.adb`.

| Mutant | Seeded bug | Failures (not counting the alignment check, which failed before Task 4.1 landed) |
| :-: | :--- | :--- |
| M1 | Wrong polynomial (16#04C11DB7#, the unreflected form) | 5: every CRC vector except empty input. Round trips still pass, because `Encode` and `Decode` agree with each other; only the vectors catch it |
| M2 | No final XOR with 16#FFFFFFFF# | 6: every CRC vector, including empty input |
| M3 | Magic check only rejects 0, not every value other than 16#BEAC# | 3: "wrong magic, valid checksum" and both bit-flip sweeps |
| M4 | `Length` check accepts trailing bytes (`>` instead of `/=`) | 4: both trailing-byte checks and both bit-flip sweeps |
| M5 | `Decode` checksums the header only, not the payload | 10: the non-empty round trips and the odd-offset decodes |
| M6 | `Decode` does not zero the checksum field before recomputing | 11: every decode that should succeed |

M3 and M4 match two of the review's missing tests: a suite without the `Bad_Magic` and trailing-byte checks would not see them.

## 7. Limits and Decisions

* **No big-endian or strict-alignment target was run.** The suite runs on x86-64 (Windows locally, Linux in CI). Endianness is checked byte by byte against fixed expectations, so a big-endian host would be tested by the same checks. Alignment is checked by `'Alignment`, not by trapping on an unaligned load.
* **Codec tests live in `demo/`** (decision 12/02/2026). `Telemetry` is a demo package, and `tests/` withs only `beacon`. `codec_tests` is a fourth main in [`demo/demo.gpr`](../demo/demo.gpr) and has its own CI step.
* **CRC vectors** were cross-checked with Python's `zlib.crc32`, which implements the same IEEE 802.3 reflected CRC.
* **Cost.** Both suites finish in well under a second.

## 8. Reproducing

```
cd tests
alr -n build
./bin/wire_tests
cd ../demo
alr -n build
./bin/codec_tests
```

A failing check prints `FAIL` and its name. The bit-flip sweeps also print up to five failing byte and bit positions. The process exits non-zero, which fails CI.

## 9. Successor Hand-off

* **Task 4.1 (Wire Header Layout):** done before this landed. Any later change to `Header` or `Reading` that breaks the layout fails these suites (§2, §3), as well as Task 4.1's compile-time checks.
* **Task 4.3 (UDP Transport Tuning):** the `Decode` status checks here cover every malformed datagram a socket could hand to the bridge. Re-run both suites after any change to `Beacon.Wire`.
