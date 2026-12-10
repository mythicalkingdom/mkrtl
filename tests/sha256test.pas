{ SPDX-License-Identifier: GPL-3.0-or-later }
Program Sha256Test;   {MKSha256: the published test vectors (FIPS 180-2, RFC 4231 case 1, RFC 7914 / 6070 PBKDF2-HMAC-SHA-256)}

{$MODE OBJFPC}
{$H+}

Uses SysUtils, MKSha256;

Var
  Fails: Integer = 0;

Function Hex(Const D: Sha256Digest): String;
  Var i: Integer;
  Begin
  Result := '';
  For i := 0 To 31 Do
    Result := Result + LowerCase(IntToHex(D[i], 2));
  End;

Procedure Check(Const Name, Got, Want: String);
  Begin
  If Got = Want Then
    WriteLn('ok   sha256: ', Name)
  Else
    Begin
    WriteLn('FAIL sha256: ', Name, ': ', Got);
    Inc(Fails);
    End;
  End;

Var
  D: Sha256Digest;
  S: AnsiString;
  Key: Array[0..19] Of Byte;
  C: Sha256Ctx;
  i: Integer;

Begin
Sha256Buf(@S, 0, D);
Check('empty', Hex(D), 'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855');
S := 'abc';
Sha256Buf(@S[1], 3, D);
Check('abc', Hex(D), 'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad');
S := 'abcdbcdecdefdefgefghfghighijhijkijkljklmklmnlmnomnopnopq';
Sha256Buf(@S[1], Length(S), D);
Check('two blocks', Hex(D), '248d6a61d20638b8e5c026930c3e6039a33ce45964ff2167f6ecedd419db06c1');
Sha256Init(C);
SetLength(S, 100); FillChar(S[1], 100, Ord('a'));
For i := 1 To 10000 Do
  Sha256Update(C, @S[1], 100);
Sha256Final(C, D);
Check('a million a, in pieces', Hex(D), 'cdc76e5c9914fb9281a1c7e284d73e67f1809a48a497200e046d39ccc7112cd0');
FillChar(Key, 20, $0b);
S := 'Hi There';
HmacSha256(@Key, 20, @S[1], 8, D);
Check('HMAC RFC 4231 case 1', Hex(D), 'b0344c61d8db38535ca8afceaf0bf12b881dc200c9833da726e9376c2e32cff7');
S := 'password';
Pbkdf2Sha256(@S[1], 8, PChar('salt'), 4, 1, D);
Check('PBKDF2 password/salt/1', Hex(D), '120fb6cffcf8b32c43e7225256c4f837a86548c92ccc35480805987cb70be17b');
Pbkdf2Sha256(@S[1], 8, PChar('salt'), 4, 2, D);
Check('PBKDF2 password/salt/2', Hex(D), 'ae4d0c95af6b46d32d0adff928f06dd02a303f8ef3c251dfd6e2d85a95474c43');
WriteLn('failures: ', Fails);
If Fails > 0 Then Halt(1);
End.
