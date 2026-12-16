#!/usr/bin/env bash
# Cross-process test (Task 4.6): runs net_publisher and net_subscriber as
# two OS processes over UDP multicast on this machine.
#
#     cd demo && alr build && bash cross_process_test.sh
#
# Runs on Linux, and on Windows under Git Bash. The programs judge their
# own runs (see src/net_demo.ads): exit 0 is a pass, 2 is a failed check,
# and anything else is a crash or a hang. This script only starts them and
# compares exit codes. There are no retries: on one machine no frame should
# be lost, so any loss is worth a look.
#
# The last two cases must fail. They show that the checks can fail: a
# subscriber that hears nothing has 0 sequence gaps, as a perfect run has.

set -u
cd "$(dirname "$0")" || exit 1

group=239.255.0.1
count=200
limit=60          # seconds before a program counts as hung (timeout exits 124)
failures=0
logs=$(mktemp -d)
trap 'rm -rf "$logs"' EXIT

# report NAME PROGRAM GOT WANTED LOG
report() {
  if [ "$3" -eq "$4" ]; then
    echo "  ok    $1: $2 exit $3"
  else
    echo "  FAIL  $1: $2 exit $3, expected $4"
    failures=$((failures + 1))
  fi
  sed "s/^/          /" "$5"
}

subscriber() { timeout "$limit" ./bin/net_subscriber "$group" "$@" > "$logs/sub" 2>&1; }
publisher()  { timeout "$limit" ./bin/net_publisher  "$group" "$@" > "$logs/pub" 2>&1; }

# Each case has its own ports (readings on the one given, commands on the
# next), so nothing left over from one case can reach another. Stay below
# 5050: a Windows service owns that one.

name="clean run, subscriber first"
subscriber 5000 30 $count & pid=$!
sleep 1
publisher 5000 $count; pub=$?
wait $pid; sub=$?
report "$name" net_subscriber $sub 0 "$logs/sub"
report "$name" net_publisher  $pub 0 "$logs/pub"

name="clean run, publisher first"
publisher 5010 $count & pid=$!
sleep 1
subscriber 5010 30 $count; sub=$?
wait $pid; pub=$?
report "$name" net_subscriber $sub 0 "$logs/sub"
report "$name" net_publisher  $pub 0 "$logs/pub"

name="every 10th frame lost, and expected"
subscriber 5020 30 $count 10 & pid=$!
publisher 5020 $count 10; pub=$?
wait $pid; sub=$?
report "$name" net_subscriber $sub 0 "$logs/sub"
report "$name" net_publisher  $pub 0 "$logs/pub"

name="every 10th frame lost, not expected: must fail"
subscriber 5030 30 $count & pid=$!
publisher 5030 $count 10; pub=$?
wait $pid; sub=$?
report "$name" net_subscriber $sub 2 "$logs/sub"
report "$name" net_publisher  $pub 0 "$logs/pub"

name="no publisher: must fail"
subscriber 5040 2 $count; sub=$?
report "$name" net_subscriber $sub 2 "$logs/sub"

echo
if [ "$failures" -eq 0 ]; then
  echo "cross-process test: all passed"
else
  echo "cross-process test: $failures failure(s)"
  exit 1
fi
