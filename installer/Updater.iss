; PrismShare-Updater.exe: upgrades an installed PrismShare to the newest version in the
; "Latest" GitHub release. PrismShare.iss installs it next to PrismShare.exe.
;
;   PrismShare-Updater.exe          Start menu "Check for PrismShare updates": shows the result
;   PrismShare-Updater.exe /auto    at Windows sign-in: quiet unless an update is available
;   PrismShare-Updater.exe /VERYSILENT /SUPPRESSMSGBOXES   unattended update, no questions
;
; How it finds the update:
;   1. Reads the asset list of {#LatestTag} from the GitHub API (LatestApi in common.iss).
;   2. Picks the highest PrismShare-<version>.exe there and compares it with the installed version
;      (DisplayVersion of PrismShare's uninstall entry).
;   3. Downloads {#LatestUrl}PrismShare-<version>.exe. When PrismShare-<version>.exe.sha256 is in
;      the release too, the download must match that SHA-256.
;   4. Closes PrismShare if it is running, replaces PrismShare.exe and records the new version.

#include "common.iss"

[Setup]
AppId={{6C1D2B8E-3F4A-4E7B-9A21-7D5C0E9B4F13}}
AppName={#AppName} Updater
AppVersion={#AppVersion}
AppPublisher={#Publisher}
AppPublisherURL={#RepoUrl}
VersionInfoVersion={#AppVersion}
VersionInfoCompany={#Publisher}
VersionInfoDescription={#AppName} Updater
VersionInfoProductName={#AppName}

PrivilegesRequired=lowest
CreateAppDir=no
Uninstallable=no
DisableWelcomePage=yes
DisableReadyPage=no
DisableFinishedPage=no
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0
; Restart Manager cannot close the portable PrismShare.exe launcher; ClosePrismShare (common.iss) does
CloseApplications=no
RestartApplications=no

OutputDir=build
OutputBaseFilename=PrismShare-Updater
SetupIconFile=assets\PrismShare.ico
WizardStyle=modern
WizardImageFile=assets\wizard-large-164.bmp,assets\wizard-large-328.bmp
WizardSmallImageFile=assets\wizard-small-55.bmp,assets\wizard-small-110.bmp
SetupLogging=yes

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Messages]
SetupAppTitle=PrismShare Updater
SetupWindowTitle=PrismShare Updater
WizardReady=Ready to Update
ReadyLabel1=The updater is ready to download and install the new version of PrismShare.
ReadyLabel2a=Click Update to continue.
ReadyLabel2b=Click Update to continue.
ButtonInstall=&Update
WizardInstalling=Updating
InstallingLabel=Please wait while PrismShare is updated.
FinishedHeadingLabel=PrismShare has been updated
FinishedLabelNoIcons=PrismShare has been updated to the new version.
FinishedLabel=PrismShare has been updated to the new version.
ClickFinish=Click Finish to close the updater.
ExitSetupTitle=Exit Updater
ExitSetupMessage=PrismShare has not been updated yet.%n%nExit the updater?

[Files]
Source: "{tmp}\PrismShare-download.exe"; DestDir: "{code:TargetDir}"; DestName: "PrismShare.exe"; Flags: external ignoreversion

[Run]
Filename: "{code:TargetDir}\PrismShare.exe"; Description: "Start PrismShare"; Flags: nowait postinstall skipifsilent

[Code]
const
  DOWNLOAD_NAME = 'PrismShare-download.exe';

var
  AutoMode: Boolean;
  InstallDir, CurrentVersion, NewVersion, NewFile, HashFile: String;
  DownloadPage: TDownloadWizardPage;

function TargetDir(Param: String): String;
begin
  Result := InstallDir;
end;

function HasParam(Name: String): Boolean;
var
  I: Integer;
begin
  Result := False;
  for I := 1 to ParamCount do
    if CompareText(ParamStr(I), Name) = 0 then Result := True;
end;

{ Reads the asset names of the Latest release and picks the newest PrismShare-<version>.exe. }
function FindLatest(var Error: String): Boolean;
var
  Json: AnsiString;
  S, Marker, Name, Ver: String;
  P, Q: Integer;
  Names: TStringList;
begin
  Result := False;
  try
    DownloadTemporaryFile('{#LatestApi}', 'latest-release.json', '', nil);
  except
    Error := GetExceptionMessage;
    Exit;
  end;
  if not LoadStringFromFile(ExpandConstant('{tmp}\latest-release.json'), Json) then begin
    Error := 'The release information could not be read.';
    Exit;
  end;

  { every asset has "browser_download_url":"https://github.com/.../releases/download/Latest/<name>" }
  S := String(Json);
  Marker := '/releases/download/{#LatestTag}/';
  Names := TStringList.Create;
  try
    P := Pos(Marker, S);
    while P > 0 do begin
      S := Copy(S, P + Length(Marker), Length(S));
      Q := Pos('"', S);
      if Q > 1 then Names.Add(Copy(S, 1, Q - 1));
      P := Pos(Marker, S);
    end;

    NewVersion := '';
    for P := 0 to Names.Count - 1 do begin
      Name := Names[P];
      if (Length(Name) > 15) and (CompareText(Copy(Name, 1, 11), 'PrismShare-') = 0) and
         (CompareText(Copy(Name, Length(Name) - 3, 4), '.exe') = 0) then begin
        Ver := Copy(Name, 12, Length(Name) - 15);
        if IsVersion(Ver) and ((NewVersion = '') or (CompareVersions(Ver, NewVersion) > 0)) then begin
          NewVersion := Ver;
          NewFile := Name;
        end;
      end;
    end;

    HashFile := '';
    if (NewFile <> '') and (Names.IndexOf(NewFile + '.sha256') >= 0) then HashFile := NewFile + '.sha256';
    Log(Format('Latest release: %d files, newest exe %s (version %s), checksum %s', [Names.Count, NewFile, NewVersion, HashFile]));
  finally
    Names.Free;
  end;

  Result := NewVersion <> '';
  if not Result then Error := 'The "{#LatestTag}" release does not contain a PrismShare-<version>.exe file.';
end;

function InitializeSetup: Boolean;
var
  Error: String;
begin
  Result := False;
  AutoMode := HasParam('/auto');
  InstallDir := InstalledDir;
  CurrentVersion := InstalledVersion;
  Log(Format('Installed: version %s in %s (auto=%d)', [CurrentVersion, InstallDir, Ord(AutoMode)]));

  if (InstallDir = '') or not FileExists(InstallDir + '\PrismShare.exe') then begin
    if not AutoMode then
      SuppressibleMsgBox('PrismShare is not installed.' + #13#10#13#10 +
        'Download PrismShare-Setup from {#RepoUrl} and run it.', mbError, MB_OK, IDOK);
    Exit;
  end;

  if not FindLatest(Error) then begin
    Log('Update check failed: ' + Error);
    if not AutoMode then
      SuppressibleMsgBox('Could not check for PrismShare updates.' + #13#10#13#10 + Error + #13#10#13#10 +
        'Check the internet connection and try again.', mbError, MB_OK, IDOK);
    Exit;
  end;

  if CompareVersions(NewVersion, CurrentVersion) <= 0 then begin
    if not AutoMode then
      SuppressibleMsgBox('PrismShare is up to date (version ' + CurrentVersion + ').', mbInformation, MB_OK, IDOK);
    Exit;
  end;

  if AutoMode then
    Result := SuppressibleMsgBox('A new version of PrismShare is available.' + #13#10#13#10 +
      'Installed version: ' + CurrentVersion + #13#10 + 'New version: ' + NewVersion + #13#10#13#10 +
      'Update now?', mbConfirmation, MB_YESNO, IDYES) = IDYES
  else
    Result := True;
end;

procedure InitializeWizard;
begin
  DownloadPage := CreateDownloadPage('Downloading PrismShare ' + NewVersion,
    'Please wait while the new version is downloaded.', nil);
  DownloadPage.ShowBaseNameInsteadOfUrl := True;
end;

function UpdateReadyMemo(Space, NewLine, MemoUserInfoInfo, MemoDirInfo, MemoTypeInfo,
  MemoComponentsInfo, MemoGroupInfo, MemoTasksInfo: String): String;
begin
  Result := 'Installed version:' + NewLine + Space + CurrentVersion + NewLine + NewLine +
            'New version:' + NewLine + Space + NewVersion + NewLine + NewLine +
            'Download:' + NewLine + Space + '{#LatestUrl}' + NewFile + NewLine + NewLine +
            'Folder:' + NewLine + Space + InstallDir;
end;

{ The SHA-256 from PrismShare-<version>.exe.sha256 ("<hash>  <file name>"), or '' when there is none. }
function ExpectedHash: String;
var
  Text: AnsiString;
begin
  Result := '';
  if HashFile = '' then Exit;
  try
    DownloadTemporaryFile('{#LatestUrl}' + HashFile, 'update.sha256', '', nil);
    if LoadStringFromFile(ExpandConstant('{tmp}\update.sha256'), Text) then
      Result := Lowercase(Copy(Trim(String(Text)), 1, 64));
  except
    Log('Checksum download failed: ' + GetExceptionMessage);
  end;
  if Length(Result) <> 64 then Result := '';
  Log('Expected SHA-256: ' + Result);
end;

{ Interactive: download with a progress page when Update is clicked. }
function NextButtonClick(CurPageID: Integer): Boolean;
begin
  Result := True;
  if CurPageID <> wpReady then Exit;
  DownloadPage.Clear;
  DownloadPage.Add('{#LatestUrl}' + NewFile, DOWNLOAD_NAME, ExpectedHash);
  DownloadPage.Show;
  try
    try
      DownloadPage.Download;
    except
      if not DownloadPage.AbortedByUser then
        SuppressibleMsgBox('The download failed: ' + GetExceptionMessage, mbCriticalError, MB_OK, IDOK);
      Result := False;
    end;
  finally
    DownloadPage.Hide;
  end;
end;

{ Silent mode has no pages: download here instead. Then close a running PrismShare. }
function PrepareToInstall(var NeedsRestart: Boolean): String;
begin
  Result := '';
  if not FileExists(ExpandConstant('{tmp}\' + DOWNLOAD_NAME)) then
    try
      DownloadTemporaryFile('{#LatestUrl}' + NewFile, DOWNLOAD_NAME, ExpectedHash, nil);
    except
      Result := 'The download failed: ' + GetExceptionMessage;
      Exit;
    end;
  Result := ClosePrismShare(WizardSilent);
end;

procedure CurStepChanged(CurStep: TSetupStep);
begin
  if CurStep = ssPostInstall then begin
    RegWriteStringValue(HKCU, UNINSTALL_KEY, 'DisplayVersion', NewVersion);
    Log('PrismShare updated to ' + NewVersion);
  end;
end;
