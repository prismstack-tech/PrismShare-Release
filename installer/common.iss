; Shared by PrismShare.iss (the setup) and Updater.iss (the updater).
; Do not change AppGuid: Windows uses it to recognise an installed PrismShare, so a new
; setup with the same GUID upgrades the existing installation instead of adding a second one.

#define AppName      "PrismShare"
#define AppGuid      "BE052FB2-59AA-4066-92DB-88FFFB7067E4"
#define Publisher    "PrismStack Technology Pvt. Ltd."
#define RepoUrl      "https://github.com/prismstack-tech/PrismShare-Release"
#define ApiRepo      "https://api.github.com/repos/prismstack-tech/PrismShare-Release"

; The updater looks only at the GitHub release with this tag. Upload every new
; PrismShare-<version>.exe (and optionally PrismShare-<version>.exe.sha256) to it.
#define LatestTag    "Latest"
#define LatestUrl    RepoUrl + "/releases/download/" + LatestTag + "/"
#define LatestApi    ApiRepo + "/releases/tags/" + LatestTag

; Per-user install: the uninstall entry lives under HKCU (no admin rights needed).
#define UninstallKey "Software\Microsoft\Windows\CurrentVersion\Uninstall\{" + AppGuid + "}_is1"
#define RunKey       "Software\Microsoft\Windows\CurrentVersion\Run"
#define RunValue     "PrismShare Updater"

#ifndef AppVersion
  #error AppVersion is not defined. Build with installer\build.ps1, or pass /DAppVersion=x.y.z to ISCC.
#endif

[Code]
const
  UNINSTALL_KEY = '{#UninstallKey}';

{ True if S is a version such as 1.2.10 (digits and dots, 1 to 4 parts). }
function IsVersion(S: String): Boolean;
var
  I, Parts: Integer;
begin
  Result := False;
  if (S = '') or (S[1] = '.') or (S[Length(S)] = '.') or (Pos('..', S) > 0) then Exit;
  Parts := 1;
  for I := 1 to Length(S) do
    if S[I] = '.' then Parts := Parts + 1
    else if (S[I] < '0') or (S[I] > '9') then Exit;
  Result := Parts <= 4;
end;

{ Removes and returns the first number of a version string ("2.10.1" -> 2, S becomes "10.1"). }
function TakeVersionPart(var S: String): Integer;
var
  P: Integer;
begin
  P := Pos('.', S);
  if P = 0 then begin Result := StrToIntDef(S, 0); S := ''; end
  else begin Result := StrToIntDef(Copy(S, 1, P - 1), 0); S := Copy(S, P + 1, Length(S)); end;
end;

{ -1 if A < B, 0 if equal, 1 if A > B. Missing parts count as 0 (1.0 = 1.0.0). }
function CompareVersions(A, B: String): Integer;
var
  I, X, Y: Integer;
begin
  Result := 0;
  A := Trim(A);
  B := Trim(B);
  for I := 1 to 4 do begin
    X := TakeVersionPart(A);
    Y := TakeVersionPart(B);
    if X < Y then begin Result := -1; Exit; end;
    if X > Y then begin Result := 1; Exit; end;
  end;
end;

{ True if a PrismShare.exe process is running (the installed copy or a portable one). }
function PrismShareRunning: Boolean;
var
  Code: Integer;
  OutFile: String;
  Text: AnsiString;
begin
  Result := False;
  // not the tmp constant: it does not exist while uninstalling
  OutFile := AddBackslash(GetTempDir) + 'prismshare-tasklist.txt';
  if Exec(ExpandConstant('{cmd}'), '/C tasklist /FI "IMAGENAME eq PrismShare.exe" /NH > "' + OutFile + '"',
          '', SW_HIDE, ewWaitUntilTerminated, Code) and LoadStringFromFile(OutFile, Text) then
    Result := Pos('prismshare.exe', Lowercase(String(Text))) > 0;
  DeleteFile(OutFile);
end;

{ The portable PrismShare.exe is a launcher without a window that waits for the app it unpacked to
  %TEMP%, so Windows Restart Manager cannot close it. Close every PrismShare process instead.
  Asks first unless Silent. Returns '' when nothing is running any more, else an error text. }
function ClosePrismShare(Silent: Boolean): String;
var
  Code, I: Integer;
begin
  Result := '';
  if not PrismShareRunning then Exit;
  if not Silent then
    if MsgBox('PrismShare is running. It must be closed to continue.' + #13#10#13#10 +
              'Any active remote session will end. Close PrismShare now?',
              mbConfirmation, MB_OKCANCEL) <> IDOK then begin
      Result := 'PrismShare is still running. Close it and try again.';
      Exit;
    end;
  Log('Closing PrismShare');
  Exec(ExpandConstant('{sys}\taskkill.exe'), '/IM PrismShare.exe /T /F', '', SW_HIDE, ewWaitUntilTerminated, Code);
  { wait for the processes to exit and release PrismShare.exe }
  for I := 1 to 20 do begin
    if not PrismShareRunning then Exit;
    Sleep(250);
  end;
  Result := 'PrismShare could not be closed. Close it (also from the notification area) and try again.';
end;

{ Version of the installed PrismShare, or '' if it is not installed. }
function InstalledVersion: String;
begin
  if not RegQueryStringValue(HKCU, UNINSTALL_KEY, 'DisplayVersion', Result) then Result := '';
end;

{ Install folder of PrismShare without a trailing backslash, or '' if it is not installed. }
function InstalledDir: String;
begin
  if not RegQueryStringValue(HKCU, UNINSTALL_KEY, 'Inno Setup: App Path', Result) then
    if not RegQueryStringValue(HKCU, UNINSTALL_KEY, 'InstallLocation', Result) then Result := '';
  Result := RemoveBackslashUnlessRoot(Result);
end;
