{ SPDX-License-Identifier: GPL-3.0-or-later }
Program CrcTest;   {Crc16 (CRC-16/XMODEM; the form of Forsberg's rz/sz, the message is followed by two zero bytes) and Crc32 (CRC-32, as the ZIP / ZMODEM one before the final complement): the check value of "123456789"}

{$MODE OBJFPC}
{$H+}

Uses SysUtils, Crc16, Crc32;

Var
  Fails: Integer = 0;
  S: String;
  C16: Word;
  C32: LongInt;
  i: Integer;

Procedure Check(Const Name: String; Got, Want: LongWord);
  Begin
  If Got = Want Then
    WriteLn('ok   crc: ', Name)
  Else
    Begin
    WriteLn('FAIL crc: ', Name, ': ', IntToHex(Got, 8), ' (wanted ', IntToHex(Want, 8), ')');
    Inc(Fails);
    End;
  End;

Begin
S := '123456789';
C16 := 0;
For i := 1 To Length(S) Do
  C16 := UpdCrc(Ord(S[i]), C16);
Check('CRC-16 (the table form without the augment) of 123456789', C16, $BEEF);
C16 := UpdCrc(0, UpdCrc(0, C16));
Check('CRC-16/XMODEM of 123456789 (two zero bytes appended, as XMODEM / ZMODEM do)', C16, $31C3);
C16 := 0;
Check('CRC-16 of nothing', C16, 0);
C32 := LongInt($FFFFFFFF);
For i := 1 To Length(S) Do
  C32 := UpdC32(Ord(S[i]), C32);
Check('CRC-32 of 123456789 (complemented)', LongWord(not C32), $CBF43926);
C32 := LongInt($FFFFFFFF);
Check('CRC-32 of nothing (complemented)', LongWord(not C32), 0);
WriteLn('failures: ', Fails);
If Fails > 0 Then Halt(1);
End.
