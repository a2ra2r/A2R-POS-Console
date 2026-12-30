; A2R SYSTEM - per-user onedir installer (no admin for install or update)
#ifndef Version
  #define Version "v222"
#endif
#ifndef SourceDir
  #define SourceDir "..\src-staff\dist\A2R_SYSTEM"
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
OutputBaseFilename=A2R_SYSTEM_{#Version}_Onedir_Setup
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

[InstallDelete]
; تحديث onedir: شيل ملفات النسخة القديمة الأول عشان ما يفضلش ملف زائد
Type: filesandordirs; Name: "{app}\_internal"

[Files]
Source: "{#SourceDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{userprograms}\A2R SYSTEM"; Filename: "{app}\A2R_SYSTEM.exe"
Name: "{userdesktop}\A2R SYSTEM"; Filename: "{app}\A2R_SYSTEM.exe"; Tasks: desktopicon

[Run]
Filename: "{app}\A2R_SYSTEM.exe"; Description: "تشغيل A2R SYSTEM"; Flags: nowait postinstall skipifsilent
