#!/bin/sh
# SPDX-License-Identifier: GPL-3.0-or-later
# run.sh - the tests of mkrtl itself (the units alone; tools/check-consumers.sh builds the programs that use them)
cd "$(dirname "$0")/.." || exit 1
mkdir -p build/o build/work/winfile build/work/sock
fail=0
python3 tests/filecalls.py src || fail=1
for t in foldtest locktest winfiletest socktest nettest sha256test crctest runtest; do
  fpc -B -Fusrc -Fisrc -FUbuild/o -FEbuild -vew tests/$t.pas > build/$t.log 2>&1 || { echo "FAIL: $t does not compile (build/$t.log)"; fail=1; continue; }
done
build/foldtest | grep -E "FAIL|failures"
build/winfiletest build/work/winfile | grep -E "^(FAIL|failures)"
build/locktest build/work 2>&1 | tail -2
build/socktest build/work/sock | grep -E "^(FAIL|skip|failures)"
build/nettest | grep -E "^(ok|FAIL|skip|failures)"
build/sha256test | grep -E "^(FAIL|failures)"
build/crctest | grep -E "^(FAIL|failures)"
build/runtest build/work | grep -E "^(FAIL|failures)"
[ $fail = 0 ] && echo "mkrtl: ok" || echo "mkrtl: FAILED"
exit $fail
