; PrismShare setup: install, upgrade and uninstall PrismShare on Windows 10/11 (x64).
;
; Build:  powershell -ExecutionPolicy Bypass -File installer\build.ps1
;         (compiles Updater.iss first, then this script, with /DAppVersion=<version>)
;
; Install:    per user, in %LOCALAPPDATA%\Programs\PrismShare (no admin rights needed).
; Upgrade:    run a newer PrismShare-Setup-<version>.exe, or let PrismShare-Updater.exe fetch the
;             newest PrismShare-<version>.exe from the "Latest" GitHub release.
; Uninstall:  Windows Settings > Apps > Installed apps > PrismShare > Uninstall.

#include "common.iss"

#define SourceExe   "..\PrismShare-" + AppVersion + ".exe"
#define UpdaterExe  "build\PrismShare-Updater.exe"

#if !FileExists(AddBackslash(SourcePath) + SourceExe)
  #error The PrismShare exe for this version was not found: SourceExe
#endif
#if !FileExists(AddBackslash(SourcePath) + UpdaterExe)
  #error UpdaterExe was not found. Compile Updater.iss first (build.ps1 does this).
#endif

[Setup]
AppId={{{#AppGuid}}
AppName={#AppName}
AppVersion={#AppVersion}
AppVerName={#AppName} {#AppVersion}
AppPublisher={#Publisher}
AppPublisherURL={#RepoUrl}
AppSupportURL={#RepoUrl}
AppUpdatesURL={#RepoUrl}/releases/tag/{#LatestTag}
AppCopyright=Copyright (c) 2026 {#Publisher}
VersionInfoVersion={#AppVersion}
VersionInfoCompany={#Publisher}
VersionInfoDescription={#AppName} Setup
VersionInfoProductName={#AppName}

; per-user install, no UAC prompt
PrivilegesRequired=lowest
DefaultDirName={autopf}\{#AppName}
DefaultGroupName={#AppName}
DisableProgramGroupPage=yes
UsePreviousAppDir=yes
UsePreviousTasks=yes

ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0

; Restart Manager cannot close the portable PrismShare.exe launcher; ClosePrismShare (common.iss) does
CloseApplications=no
RestartApplications=no

UninstallDisplayName={#AppName}
UninstallDisplayIcon={app}\PrismShare.exe

OutputDir=..
OutputBaseFilename=PrismShare-Setup-{#AppVersion}
SetupIconFile=assets\PrismShare.ico
WizardStyle=modern
WizardImageFile=assets\wizard-large-164.bmp,assets\wizard-large-328.bmp
WizardSmallImageFile=assets\wizard-small-55.bmp,assets\wizard-small-110.bmp
; the app exe is already compressed, so maximum LZMA2 gains little; keep it fast
Compression=lzma2/normal
SolidCompression=yes
SetupLogging=yes

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"
Name: "autoupdate"; Description: "Check for PrismShare updates when I sign in to Windows"; GroupDescription: "Updates:"

[Files]
Source: "{#SourceExe}"; DestDir: "{app}"; DestName: "PrismShare.exe"; Flags: ignoreversion
Source: "{#UpdaterExe}"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{group}\{#AppName}"; Filename: "{app}\PrismShare.exe"; AppUserModelID: "com.prismstack.prismshare"
Name: "{group}\Check for PrismShare updates"; Filename: "{app}\PrismShare-Updater.exe"
Name: "{group}\Uninstall {#AppName}"; Filename: "{uninstallexe}"
Name: "{autodesktop}\{#AppName}"; Filename: "{app}\PrismShare.exe"; Tasks: desktopicon; AppUserModelID: "com.prismstack.prismshare"

[Registry]
Root: HKCU; Subkey: "{#RunKey}"; ValueType: string; ValueName: "{#RunValue}"; \
  ValueData: """{app}\PrismShare-Updater.exe"" /auto"; Tasks: autoupdate; Flags: uninsdeletevalue

[Run]
Filename: "{app}\PrismShare.exe"; Description: "{cm:LaunchProgram,{#AppName}}"; Flags: nowait postinstall skipifsilent

[Code]
{ Warn before replacing a newer installed version with this older one. }
function InitializeSetup: Boolean;
var
  Current: String;
begin
  Result := True;
  Current := InstalledVersion;
  if (Current <> '') and (CompareVersions(Current, '{#AppVersion}') > 0) then
    Result := SuppressibleMsgBox(
      'PrismShare ' + Current + ' is installed, which is newer than this setup ({#AppVersion}).' + #13#10#13#10 +
      'Do you want to replace it with the older version {#AppVersion}?',
      mbConfirmation, MB_YESNO or MB_DEFBUTTON2, IDNO) = IDYES;
end;

{ Close a running PrismShare so that PrismShare.exe can be replaced. }
function PrepareToInstall(var NeedsRestart: Boolean): String;
begin
  Result := ClosePrismShare(WizardSilent);
end;

{ PrismShare.exe cannot be deleted while it runs. }
function InitializeUninstall: Boolean;
var
  Error: String;
begin
  Error := ClosePrismShare(UninstallSilent);
  Result := Error = '';
  if not Result and not UninstallSilent then MsgBox(Error, mbError, MB_OK);
end;

{ An upgrade with the "check at sign-in" box cleared must remove the value set by an earlier install. }
procedure CurStepChanged(CurStep: TSetupStep);
begin
  if (CurStep = ssPostInstall) and not WizardIsTaskSelected('autoupdate') then
    RegDeleteValue(HKCU, '{#RunKey}', '{#RunValue}');
end;

{ Settings and logs live in %APPDATA%\PrismShare. Keep them unless the user asks to delete them. }
procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
var
  DataDir: String;
begin
  if CurUninstallStep <> usPostUninstall then Exit;
  RegDeleteValue(HKCU, '{#RunKey}', '{#RunValue}');
  DataDir := ExpandConstant('{userappdata}\PrismShare');
  if UninstallSilent or not DirExists(DataDir) then Exit;
  if MsgBox('Do you also want to delete your PrismShare settings and logs?' + #13#10 + DataDir,
            mbConfirmation, MB_YESNO or MB_DEFBUTTON2) = IDYES then
    DelTree(DataDir, True, True, True);
end;
