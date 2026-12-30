; A2R SYSTEM Generic - per-user onedir installer (no admin for install or update)
#ifndef Version
  #define Version "v231"
#endif
#ifndef SourceDir
  #define SourceDir "..\dist-onedir\A2R_SYSTEM_Generic"
#endif

[Setup]
AppId={{9CC19952-AF5C-41B5-B7B2-C7CDAC068A53}
AppName=A2R SYSTEM Generic
AppVersion={#Version}
AppPublisher=Ahmed Ramadan
DefaultDirName={localappdata}\Programs\A2R SYSTEM Generic
DisableDirPage=yes
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
OutputDir=..\dist-installer
OutputBaseFilename=A2R_SYSTEM_{#Version}_Generic_Setup
SetupIconFile=..\app.ico
UninstallDisplayIcon={app}\A2R_SYSTEM_Generic.exe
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
Name: "{userprograms}\A2R SYSTEM Generic"; Filename: "{app}\A2R_SYSTEM_Generic.exe"
Name: "{userdesktop}\A2R SYSTEM Generic"; Filename: "{app}\A2R_SYSTEM_Generic.exe"; Tasks: desktopicon

[Run]
Filename: "{app}\A2R_SYSTEM_Generic.exe"; Description: "تشغيل A2R SYSTEM Generic"; Flags: nowait postinstall skipifsilent
