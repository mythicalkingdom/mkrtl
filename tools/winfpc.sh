#!/bin/sh
# SPDX-License-Identifier: GPL-3.0-or-later
# winfpc.sh - the Free Pascal compiler for win64 with the flags the Windows checks use (a cross compiler: output goes to build/win/o of the directory it is run in)
# usage: <path to mkrtl>/tools/winfpc.sh [fpc options] src/Unit.pas      run in the project (mk-fpc, mkdraw8 ...) that is built; needs MK_WIN64_UNITS (the win64 units of the run-time library)
# The project's own src/ and the src/ of mkrtl are on the unit and include paths.
U=$MK_WIN64_UNITS
[ -f "$U/sysutils.ppu" ] || { echo "winfpc: set MK_WIN64_UNITS to the win64 units of the run-time library" >&2; exit 2; }
RTL=$(cd "$(dirname "$0")/.." && pwd)
SRC=$(cd "$U/../../.." && pwd)
P=$SRC/packages
HOSTREG="${MKHOSTREG:-../mkhostreg-fpc/src}"
mkdir -p build/win/o
exec fpc -Twin64 -Px86_64 -Fu"$U" -Fu$P/rtl-extra/src/win -Fu$P/rtl-extra/src/inc -Fi$P/rtl-extra/src/win -Fi$P/rtl-extra/src/inc \
  -Fu$P/winunits-base/src -Fu$P/paszlib/src -Fu$P/hash/src -Fu$P/fcl-base/src -Fu$P/openssl/src -Fu$P/fcl-json/src -Fu$P/rtl-objpas/src/inc -Fu$P/rtl-objpas/src/win \
  -Fi$P/fcl-json/src -Fi$P/rtl-objpas/src/win -Fi$P/rtl-objpas/src/inc -Fu$P/fcl-process/src -Fu$P/fcl-process/src/win -Fi$P/fcl-process/src -Fi$P/fcl-process/src/win \
  -Fu$P/fv/src -Fi$P/fv/src -Fu$P/rtl-console/src/win -Fu$P/rtl-console/src/inc -Fi$P/rtl-console/src/win -Fi$P/rtl-console/src/inc -Fu"$HOSTREG" -Fusrc -Fu"$RTL/src" -Fi"$RTL/src" -FUbuild/win/o -XPx86_64-w64-mingw32- "$@"
