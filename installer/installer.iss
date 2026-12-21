; Inno Setup script for Log Lens.
; Compile with the Inno Setup Compiler (ISCC.exe) — either open this file in
; the Inno Setup IDE and click Compile, or from a command prompt:
;     "C:\Program Files (x86)\Inno Setup 6\ISCC.exe" installer.iss
;
; Prerequisite handled automatically: Visual C++ Redistributable x64 (downloaded if missing).
; Requires Inno Setup 6.1 or newer.
; Produces: Output\LogLensSetup-<version>.exe
; Running that installer gives the user: a Start Menu entry, an optional
; desktop shortcut, a proper Windows uninstaller entry (Add/Remove Programs),
; and a normal "Next > Next > Install > Finish" wizard.

#define MyAppName "Log Lens"
#define MyAppVersion "3.1.1"
#define MyAppPublisher "Log Lens"
#define MyAppExeName "LogLens.exe"

[Setup]
AppId={{B6E1B2B0-6C0A-4A6E-9B0F-LOGLENS00001}}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
DefaultDirName={autopf}\{#MyAppName}
DefaultGroupName={#MyAppName}
DisableProgramGroupPage=yes
OutputDir=Output
OutputBaseFilename=LogLensSetup-{#MyAppVersion}
Compression=lzma2
SolidCompression=yes
SetupIconFile=favicon.ico
UninstallDisplayIcon={app}\{#MyAppExeName}
WizardStyle=modern
ArchitecturesInstallIn64BitMode=x64compatible

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "Create a &desktop shortcut"; GroupDescription: "Additional shortcuts:"

[Files]
; PyInstaller's --onedir output (dist\LogLens\*) gets copied wholesale;
; if you built with --onefile instead, change this to just the one .exe —
; see BUILD.md for which one the batch script uses and why.
Source: "dist\LogLens\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"
Name: "{group}\Uninstall {#MyAppName}"; Filename: "{uninstallexe}"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon

[Run]
Filename: "{tmp}\vc_redist.x64.exe"; Parameters: "/install /quiet /norestart"; StatusMsg: "Installing Microsoft Visual C++ Runtime (required by Log Lens)..."; Check: VCRedistNeeded; Flags: waituntilterminated
Filename: "{app}\{#MyAppExeName}"; Description: "Launch {#MyAppName}"; Flags: nowait postinstall skipifsilent

[Code]
{ Prerequisite: Microsoft Visual C++ 2015-2022 Redistributable (x64), needed by Qt.
  Python and PySide6 are already bundled inside the app, so nothing else is required. }
var
  DownloadPage: TDownloadWizardPage;

function VCRedistInstalled: Boolean;
var
  Installed: Cardinal;
begin
  Result := RegQueryDWordValue(HKLM, 'SOFTWARE\Microsoft\VisualStudio\14.0\VC\Runtimes\x64', 'Installed', Installed)
            and (Installed = 1);
end;

function VCRedistNeeded: Boolean;
begin
  Result := (not VCRedistInstalled) and FileExists(ExpandConstant('{tmp}\vc_redist.x64.exe'));
end;

procedure InitializeWizard;
begin
  DownloadPage := CreateDownloadPage(SetupMessage(msgWizardPreparing), SetupMessage(msgPreparingDesc), nil);
end;

function NextButtonClick(CurPageID: Integer): Boolean;
begin
  Result := True;
  if (CurPageID = wpReady) and (not VCRedistInstalled) then
  begin
    DownloadPage.Clear;
    DownloadPage.Add('https://aka.ms/vs/17/release/vc_redist.x64.exe', 'vc_redist.x64.exe', '');
    DownloadPage.Show;
    try
      try
        DownloadPage.Download;
      except
        if DownloadPage.AbortedByUser then
          Result := False
        else
          MsgBox('Could not download the Microsoft Visual C++ Runtime automatically:' + #13#10 +
                 GetExceptionMessage + #13#10#13#10 +
                 'Setup will continue. If Log Lens does not start, install it from' + #13#10 +
                 'https://aka.ms/vs/17/release/vc_redist.x64.exe', mbInformation, MB_OK);
      end;
    finally
      DownloadPage.Hide;
    end;
  end;
end;
