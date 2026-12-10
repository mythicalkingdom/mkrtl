# mkrtl

The base units of the MK programs (mk-fpc, mkbink, mklua, mkedit, mktui ...): one source that all of them build against, so that there are no copies to keep in sync.
Free Pascal 3.2.2, Linux first, Windows kept working.  GPL-3.0-or-later.

| unit | what |
|---|---|
| MKString, MKDos | strings, DOS-style helpers |
| MKPlat, MKFileWin | the platform (Unix / Windows) |
| MKFile, MKFFile | **all** file and folder calls (`mf...`), locks, file with a name that the case does not matter for |
| MKSock | sockets (Unix and Winsock) |
| MKJsonSafe | safe reading of JSON |
| MKCp437, MKFold, MKSgr, MKExtColor | the terminal: CP437, folding Unicode to CP437, SGR, 256 / 24 bit colours |

`src/MKB.Def` is the set of compiler switches every unit includes; `MKFoldTab.Inc` is generated (by `tools/gen-fold-table.py` in mk-fpc, which reads the glyph tables of the MKTerm web client).

## Use

Build against a sibling checkout: `fpc -Fu../mkrtl/src -Fi../mkrtl/src ...`.  mk-fpc takes the path from `MKRTL` (default `../mkrtl`; a release has it as a git submodule).
Windows cross builds: `tools/winfpc.sh` (run in the project that is built; needs `MK_WIN64_UNITS`).

## Rules

* **Layering:** a unit here uses only units here and the compiler's own.  mk-fpc's `tools/depmap.py --check` tests it.
* Every file call goes through MKFile (`tests/filecalls.py`).
* A change here is tested with `tests/run.sh` and then by building the programs that use it (`tools/check-consumers.sh`).

## Tests

`tests/run.sh`: builds and runs `foldtest`, `locktest` and `winfiletest`, and runs `filecalls.py` on `src/`.
