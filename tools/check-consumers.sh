#!/bin/sh
# SPDX-License-Identifier: GPL-3.0-or-later
# check-consumers.sh - builds the projects that use mkrtl against this working copy (run it before a change to a unit is committed)
# usage: tools/check-consumers.sh [project directory ...]   default: ../mk-fpc ../mkbink ../mklua  (the ones that are there)
RTL=$(cd "$(dirname "$0")/.." && pwd)
[ $# -gt 0 ] || set -- ../mk-fpc ../mkbink ../mklua
fail=0
for d in "$@"; do
  [ -d "$d" ] || { echo "check-consumers: $d is not there, skipped"; continue; }
  if [ -x "$d/build.sh" ]; then
    echo "== $d: build.sh (a full build)"; ( cd "$d" && MKRTL="$RTL" ./build.sh > "$RTL/build/consumer-$(basename "$d").log" 2>&1 ) && echo "   built" || { echo "   FAILED, see build/consumer-$(basename "$d").log"; fail=1; }
  else echo "check-consumers: $d has no build.sh"; fail=1; fi
done
exit $fail
