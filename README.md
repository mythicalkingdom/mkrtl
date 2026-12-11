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
| MKRun | running a program (output collected, time limit, environment) or a shell command line (waiting or in the background), is a process id in use; Linux and Windows (from mk-fpc's MKProc, as `run...`) |
| MKFdIO | reading, writing and waiting on a descriptor (socket, pipe, pty, console) and the terminal modes; Linux and Windows |
| MKSignal | what stops or nudges a long-running program (SIGTERM / SIGHUP; Ctrl-C and console close on Windows) |
| Crc16, Crc32 | the CRCs of XMODEM / ZMODEM |
| MKSha256 | SHA-256, HMAC-SHA-256, PBKDF2 (no other units) |
| MKNet | addresses, connect and listen over IPv4 and IPv6 |
| MKTlsLib, MKTls | OpenSSL loaded when wanted (nothing linked), TLS over an MKSock connection |
| MKHttp, MKFtp | a small HTTP/1.1 client (plain or TLS, bodies from and to files), an FTP client |
| MKCp437, MKFold, MKSgr, MKExtColor | the terminal: CP437, folding Unicode to CP437, SGR, 256 / 24 bit colours |

`src/MKB.Def` is the set of compiler switches every unit includes; `MKFoldTab.Inc` is generated (by `tools/gen-fold-table.py` in mk-fpc, which reads the glyph tables of the MKTerm web client).

## Use

Build against a sibling checkout: `fpc -Fu../mkrtl/src -Fi../mkrtl/src ...`.  mk-fpc takes the path from `MKRTL` (default `../mkrtl`; a release has it as a git submodule).
Windows cross builds: `tools/winfpc.sh` (run in the project that is built; needs `MK_WIN64_UNITS`).
Arm64 Linux cross builds: `tools/arm64-fpc.sh [fpc options] src/Program.pas` (run in the project), or in a script `. "$MKRTL/tools/arm64-toolchain.sh"` and use `$CROSS`; the RTL and packages for aarch64 are built once into `A64` (`~/.local/share/fpc-a64linux`).

## Rules

* **Layering:** a unit here uses only units here and the compiler's own.  mk-fpc's `tools/depmap.py --check` tests it.
* Every file call goes through MKFile (`tests/filecalls.py`).
* A change here is tested with `tests/run.sh` and then by building the programs that use it (`tools/check-consumers.sh`).

## Tests

`tests/run.sh`: builds and runs `foldtest`, `locktest`, `winfiletest`, `socktest`, `nettest`, `sha256test`, `crctest` and `runtest`, and runs `filecalls.py` on `src/`.
