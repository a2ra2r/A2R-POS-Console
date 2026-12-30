; A2R SYSTEM Supervisor - per-user onedir installer (no admin for install or update)
#ifndef Version
  #define Version "v223"
#endif
#ifndef SourceDir
  #define SourceDir "..\src-supervisor\dist\A2R_SYSTEM_Supervisor"
#endif

[Setup]
AppId={{5D91E8A7-2F44-4C6B-BE03-7A19C5D62E48}
AppName=A2R SYSTEM Supervisor
AppVersion={#Version}
AppPublisher=Ahmed Ramadan
DefaultDirName={localappdata}\Programs\A2R SYSTEM Supervisor
DisableDirPage=yes
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
OutputDir=..\dist-installer
OutputBaseFilename=A2R_SYSTEM_{#Version}_Supervisor_Onedir_Setup
SetupIconFile=..\app.ico
UninstallDisplayIcon={app}\A2R_SYSTEM_Supervisor.exe
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
CloseApplications=yes
RestartApplications=no
UsePreviousAppDir=no
CreateUninstallRegKey=yes

[Tasks]
Name: "desktopicon"; Description: "إنشاء اختصار على سطح المكتب"; GroupDescription: "اختصارات:"

[InstallDelete]
; تحديث onedir: شيل ملفات النسخة القديمة الأول عشان ما يفضلش ملف زائد
Type: filesandordirs; Name: "{app}\_internal"

[Files]
Source: "{#SourceDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{userprograms}\A2R SYSTEM Supervisor"; Filename: "{app}\A2R_SYSTEM_Supervisor.exe"
Name: "{userdesktop}\A2R SYSTEM Supervisor"; Filename: "{app}\A2R_SYSTEM_Supervisor.exe"; Tasks: desktopicon

[Run]
Filename: "{app}\A2R_SYSTEM_Supervisor.exe"; Description: "تشغيل A2R SYSTEM Supervisor"; Flags: nowait postinstall skipifsilent
