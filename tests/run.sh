#!/bin/sh
# SPDX-License-Identifier: GPL-3.0-or-later
# run.sh - the tests of mkrtl itself (the units alone; tools/check-consumers.sh builds the programs that use them)
cd "$(dirname "$0")/.." || exit 1
mkdir -p build/o build/work/winfile
fail=0
python3 tests/filecalls.py src || fail=1
for t in foldtest locktest winfiletest; do
  fpc -B -Fusrc -Fisrc -FUbuild/o -FEbuild -vew tests/$t.pas > build/$t.log 2>&1 || { echo "FAIL: $t does not compile (build/$t.log)"; fail=1; continue; }
done
build/foldtest | grep -E "FAIL|failures"
build/winfiletest build/work/winfile | grep -E "^(FAIL|failures)"
build/locktest build/work 2>&1 | tail -2
[ $fail = 0 ] && echo "mkrtl: ok" || echo "mkrtl: FAILED"
exit $fail
