; A2R SYSTEM - per-user installer (no admin for install or update)
#ifndef Version
  #define Version "v222"
#endif
#ifndef SourceExe
  #define SourceExe "..\payload\staff\A2R_SYSTEM_v222.exe"
#endif

[Setup]
AppId={{8F3A2C41-6B7D-4E19-9A52-1C4D8E7F0B31}
AppName=A2R SYSTEM
AppVersion={#Version}
AppPublisher=Ahmed Ramadan
DefaultDirName={localappdata}\Programs\A2R SYSTEM
DisableDirPage=yes
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
OutputDir=..\dist-installer
OutputBaseFilename=A2R_SYSTEM_{#Version}_Setup
SetupIconFile=..\app.ico
UninstallDisplayIcon={app}\A2R_SYSTEM.exe
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
CloseApplications=yes
RestartApplications=no
UsePreviousAppDir=no
CreateUninstallRegKey=yes

[Tasks]
Name: "desktopicon"; Description: "إنشاء اختصار على سطح المكتب"; GroupDescription: "اختصارات:"

[Files]
Source: "{#SourceExe}"; DestDir: "{app}"; DestName: "A2R_SYSTEM.exe"; Flags: ignoreversion

[Icons]
Name: "{userprograms}\A2R SYSTEM"; Filename: "{app}\A2R_SYSTEM.exe"
Name: "{userdesktop}\A2R SYSTEM"; Filename: "{app}\A2R_SYSTEM.exe"; Tasks: desktopicon

[Run]
Filename: "{app}\A2R_SYSTEM.exe"; Description: "تشغيل A2R SYSTEM"; Flags: nowait postinstall skipifsilent
