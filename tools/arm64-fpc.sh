#!/bin/sh
# SPDX-License-Identifier: GPL-3.0-or-later
# arm64-fpc.sh - the aarch64 Linux cross compiler (see arm64-toolchain.sh) for one command line, run in the project that is built:
#   <path to mkrtl>/tools/arm64-fpc.sh [fpc options] src/Program.pas
# The src/ of mkrtl is on the unit and include paths (the project's own src/ is not: give -Fu for it).
RTL=$(cd "$(dirname "$0")/.." && pwd)
. "$RTL/tools/arm64-toolchain.sh" || exit 1
exec $CROSS -Fu"$RTL/src" -Fi"$RTL/src" "$@"
