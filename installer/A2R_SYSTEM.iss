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
#ifdef ConsoleOnly
OutputBaseFilename=A2R_SYSTEM_{#Version}_Onedir_Setup_ConsoleOnly
#else
OutputBaseFilename=A2R_SYSTEM_{#Version}_Onedir_Setup
#endif
SetupIconFile=..\app.ico
UninstallDisplayIcon={app}\A2R_SYSTEM.exe
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
CloseApplications=yes
RestartApplications=no
UsePreviousAppDir=no
CreateUninstallRegKey=yes

#ifndef ConsoleOnly
[Types]
Name: "console"; Description: "الكونسول بس"
Name: "custom"; Description: "اختيار اللي ينزل"; Flags: iscustom

[Components]
Name: "console"; Description: "الكونسول {#Version}"; Types: console custom; Flags: fixed
Name: "chrome115"; Description: "جوجل كروم 115.0.5790.102 (64-bit) — أوفلاين جوه الإنستولر، لليوزر بس من غير أدمن"; Types: custom
Name: "printer"; Description: "تعريف برنتر XP-80C النضيف (طابعة A2R SYSTEM) + مقاس 57x90 — أوفلاين، بيطلب أدمن ليه هو بس"; Types: custom
Name: "onlyoffice"; Description: "بديل إكسل ONLYOFFICE (بيفتح ملفات xlsx، أوفلاين جوه الإنستولر، من غير ترخيص — لليوزر بس من غير أدمن)"; Types: custom
#endif

[Tasks]
Name: "desktopicon"; Description: "إنشاء اختصار على سطح المكتب"; GroupDescription: "اختصارات:"

[InstallDelete]
; تحديث onedir: شيل ملفات النسخة القديمة الأول عشان ما يفضلش ملف زائد
Type: filesandordirs; Name: "{app}\_internal"

[Files]
#ifdef ConsoleOnly
Source: "{#SourceDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs
#else
Source: "{#SourceDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs; Components: console
#endif
#ifndef ConsoleOnly
Source: "extras\install-chrome115.ps1"; DestDir: "{tmp}"; Flags: deleteafterinstall; Components: chrome115
Source: "extras\payload\chrome-win64.zip"; DestDir: "{tmp}\payload"; Flags: deleteafterinstall; Components: chrome115
Source: "extras\payload\chrome-win64.zip.sha256"; DestDir: "{tmp}\payload"; Flags: deleteafterinstall; Components: chrome115
Source: "extras\install-printer-xp80t.ps1"; DestDir: "{tmp}"; Flags: deleteafterinstall; Components: printer
Source: "extras\printer\driver\XP80C.inf"; DestDir: "{tmp}\printer\driver"; Flags: deleteafterinstall; Components: printer
Source: "extras\printer\driver\XP80C.GPD"; DestDir: "{tmp}\printer\driver"; Flags: deleteafterinstall; Components: printer
Source: "extras\printer\driver\XP80C.INI"; DestDir: "{tmp}\printer\driver"; Flags: deleteafterinstall; Components: printer
Source: "extras\printer\driver\XP80C.DLL.b64"; DestDir: "{tmp}\printer\driver"; Flags: deleteafterinstall; Components: printer
Source: "extras\printer\driver\XP80RES.DLL.b64"; DestDir: "{tmp}\printer\driver"; Flags: deleteafterinstall; Components: printer
Source: "extras\printer\SHA256SUMS.txt"; DestDir: "{tmp}\printer"; Flags: deleteafterinstall; Components: printer
Source: "extras\printer\README-AR.txt"; DestDir: "{tmp}\printer"; Flags: deleteafterinstall; Components: printer
Source: "extras\install-onlyoffice.ps1"; DestDir: "{tmp}"; Flags: deleteafterinstall; Components: onlyoffice
Source: "extras\payload\onlyoffice\DesktopEditors_x64.zip"; DestDir: "{tmp}\payload\onlyoffice"; Flags: deleteafterinstall; Components: onlyoffice
Source: "extras\payload\onlyoffice\DesktopEditors_x64.zip.sha256"; DestDir: "{tmp}\payload\onlyoffice"; Flags: deleteafterinstall; Components: onlyoffice
#endif

[Icons]
Name: "{userprograms}\A2R SYSTEM"; Filename: "{app}\A2R_SYSTEM.exe"
Name: "{userdesktop}\A2R SYSTEM"; Filename: "{app}\A2R_SYSTEM.exe"; Tasks: desktopicon

[Run]
#ifndef ConsoleOnly
Filename: "powershell.exe"; Parameters: "-NoProfile -ExecutionPolicy Bypass -File ""{tmp}\install-chrome115.ps1"""; StatusMsg: "تثبيت جوجل كروم 115 لليوزر..."; Flags: waituntilterminated; Components: chrome115
Filename: "powershell.exe"; Parameters: "-NoProfile -ExecutionPolicy Bypass -File ""{tmp}\install-printer-xp80t.ps1"" -NoPause"; StatusMsg: "تثبيت تعريف البرنتر ومقاس 57x90..."; Flags: waituntilterminated; Components: printer
Filename: "powershell.exe"; Parameters: "-NoProfile -ExecutionPolicy Bypass -File ""{tmp}\install-onlyoffice.ps1"""; StatusMsg: "تثبيت بديل إكسل ONLYOFFICE..."; Flags: waituntilterminated; Components: onlyoffice
#endif
Filename: "{app}\A2R_SYSTEM.exe"; Description: "تشغيل A2R SYSTEM"; Flags: nowait postinstall skipifsilent
