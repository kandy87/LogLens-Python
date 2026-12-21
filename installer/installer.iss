; Inno Setup script for Log Lens.
; Compile with the Inno Setup Compiler (ISCC.exe) — either open this file in
; the Inno Setup IDE and click Compile, or from a command prompt:
;     "C:\Program Files (x86)\Inno Setup 6\ISCC.exe" installer.iss
;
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
Filename: "{app}\{#MyAppExeName}"; Description: "Launch {#MyAppName}"; Flags: nowait postinstall skipifsilent
