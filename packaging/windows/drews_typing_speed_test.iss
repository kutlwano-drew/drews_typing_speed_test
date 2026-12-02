#ifndef BuildDir
  #define BuildDir "..\..\build\windows\x64\runner\Release"
#endif

#ifndef OutDir
  #define OutDir "..\..\dist\windows"
#endif

#ifndef AppVersion
  #define AppVersion "1.0.0"
#endif

#ifndef ReleaseTag
  #define ReleaseTag "v1.0.0"
#endif

#define AppName "Drew's Typing Speed Test"
#define AppExeName "drews_typing_speed_test.exe"
#define AppPublisher "Drew"
#define AppId "{{7B4F4A0B-8D13-4E44-BB37-9A4B4E2F6D11}"

[Setup]
AppId={#AppId}
AppName={#AppName}
AppVersion={#AppVersion}
AppPublisher={#AppPublisher}

DefaultDirName={autopf}\Drew's Typing Speed Test
DefaultGroupName={#AppName}

OutputDir={#OutDir}
OutputBaseFilename=drews_typing_speed_test-{#ReleaseTag}-windows-x64-setup

Compression=lzma2
SolidCompression=yes

ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible

PrivilegesRequired=admin

DisableProgramGroupPage=yes
WizardStyle=modern

UninstallDisplayName={#AppName}
Uninstallable=yes

[Files]
Source: "{#BuildDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autoprograms}\{#AppName}"; Filename: "{app}\{#AppExeName}"
Name: "{autodesktop}\{#AppName}"; Filename: "{app}\{#AppExeName}"

[Run]
Filename: "{app}\{#AppExeName}"; Description: "Launch {#AppName}"; Flags: nowait postinstall skipifsilent