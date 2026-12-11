{ SPDX-License-Identifier: GPL-3.0-or-later }
Program RunTest;
{ MKRun: a program run with its output collected (exit status, environment, time limit), a command line run through the shell, one started in the background.
  The test program is its own child ("runtest child <mode>").  The checks of the shell use sh syntax: Linux only.  The Windows branch of MKRun compiles (tools/winfpc.sh) and has not been run.
  Argument: a folder for the files of the test (optional). }

{$MODE OBJFPC}
{$H+}

Uses SysUtils, MKRun, MKPlat, MKFile;

Var
  Fails: Integer = 0;
  O: AnsiString;
  Rc: LongInt;
  T0: QWord;
  Dir, F: String;
  N: Integer;
  Tx: Text;

Procedure Check(Ok: Boolean; Const What: String);
  Begin
  If Ok Then
    WriteLn('ok   ', What)
  Else
    Begin
    WriteLn('FAIL ', What);
    Inc(Fails);
    End;
  End;


Procedure Child(Const Mode: String);
  Begin
  If Mode = 'echo' Then
    Begin
    WriteLn('hello from the child');
    Halt(0);
    End;
  If Mode = 'exit3' Then
    Begin
    WriteLn('going');
    Halt(3);
    End;
  If Mode = 'env' Then
    Begin
    WriteLn('MKTEST=', SysUtils.GetEnvironmentVariable('MKTEST'));
    Halt(0);
    End;
  If Mode = 'args' Then
    Begin
    WriteLn('[', ParamStr(3), '][', ParamStr(4), ']');
    Halt(0);
    End;
  If Mode = 'sleep' Then
    Begin
    Sleep(60000);
    Halt(0);
    End;
  Halt(9);
  End;


Begin
If (ParamCount >= 2) And (ParamStr(1) = 'child') Then
  Child(ParamStr(2));
If ParamCount >= 1 Then
  Dir := ParamStr(1)
Else
  Dir := MKTempDir;

Rc := runCapture(ParamStr(0), [ParamStr(0), 'child', 'echo'], [], '', 20, 60000, O);
Check((Rc = 0) And (Pos('hello from the child', O) > 0), 'run and collect the output');
Rc := runCapture(ParamStr(0), [ParamStr(0), 'child', 'exit3'], [], '', 20, 60000, O);
Check((Rc = 3) And (Pos('going', O) > 0), 'the exit status comes back: ' + IntToStr(Rc));
Rc := runCapture(ParamStr(0), [ParamStr(0), 'child', 'env'], ['MKTEST=value 1'], '', 20, 60000, O);
Check(Pos('MKTEST=value 1', O) > 0, 'a variable added to the environment: ' + Trim(O));
Rc := runCapture(ParamStr(0), [ParamStr(0), 'child', 'args', 'two words', 'x y'], [], '', 20, 60000, O);
Check(Pos('[two words][x y]', O) > 0, 'arguments with a blank arrive whole: ' + Trim(O));
T0 := GetTickCount64;
Rc := runCapture(ParamStr(0), [ParamStr(0), 'child', 'sleep'], [], '', 2, 60000, O);
Check(Rc = -2, 'a program that takes too long is killed: ' + IntToStr(Rc));
Check(GetTickCount64 - T0 < 15000, 'and it is done at about the time limit: ' + IntToStr(GetTickCount64 - T0) + ' ms');
Rc := runCapture('/no/such/program', ['x'], [], '', 5, 1000, O);
Check(Rc <> 0, 'a program that is not there: no success (' + IntToStr(Rc) + ')');
Check(runAlive(LongInt(MKProcessID)), 'runAlive: this process');
Check(Not runAlive(2000000000), 'runAlive: a process that is not there');
Check(Not runAlive(0), 'runAlive: 0 is no process');

{ the shell }
Check(runShell('exit 0', 0) = 0, 'runShell: exit 0');
Check(runShell('exit 7', 0) = 7, 'runShell: exit 7');
{$IFDEF UNIX}
Check(runShell('kill -TERM $$', 0) = 128 + 15, 'runShell: killed by a signal is 128 + the signal');
{$ENDIF}
F := IncludeTrailingPathDelimiter(Dir) + 'runtest.out';
Check(runShell('echo ' + runShellQuote('a b''c') + ' > ' + runShellQuote(F), 0) = 0, 'runShell: a quoted word and a redirection');
Assign(Tx, F);
Reset(Tx);
ReadLn(Tx, F);
Close(Tx);
Check(F = 'a b''c', 'runShellQuote: the word arrives whole: ' + F);
F := IncludeTrailingPathDelimiter(Dir) + 'runtest.bg';
mfDeleteFile(F);
Check(runShellBackground('echo done > ' + runShellQuote(F)), 'runShellBackground: started');
N := 0;
While (Not mfFileExists(F)) And (N < 100) Do
  Begin
  Sleep(50);
  Inc(N);
  End;
Check(mfFileExists(F), 'runShellBackground: the command ran');
T0 := GetTickCount64;
Check(runShellBackground('sleep 5'), 'runShellBackground: a long command');
Check(GetTickCount64 - T0 < 2000, 'and does not wait for it');
WriteLn('failures: ', Fails);
If Fails > 0 Then
  Halt(1);
End.
