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

[Code]
{ تنبيه النوع المختلف والرجوع لنسخة أقدم — نفس النوع تحديث دايمًا مهما كان الرقم }
function InstalledInfo(const AppId: String; var DispName, DispVer: String): Boolean;
var
  Key: String;
begin
  Key := 'Software\Microsoft\Windows\CurrentVersion\Uninstall\{' + AppId + '}_is1';
  Result := RegQueryStringValue(HKCU, Key, 'DisplayName', DispName);
  if Result then
  begin
    if not RegQueryStringValue(HKCU, Key, 'DisplayVersion', DispVer) then
      DispVer := '';
    if DispVer <> '' then DispVer := ' — الإصدار ' + DispVer;
  end;
end;

function VersionNum(const V: String): Integer;
var
  I: Integer;
  Digits: String;
begin
  Digits := '';
  for I := 1 to Length(V) do
    if (V[I] >= '0') and (V[I] <= '9') then Digits := Digits + V[I];
  Result := StrToIntDef(Digits, 0);
end;

function InitializeSetup(): Boolean;
var
  Name, Ver, Others: String;
  OwnNum, NewNum: Integer;
begin
  Result := True;
  { نفس النوع: لو اللي على الجهاز أعلى رقمًا، قول صراحة إنه رجوع لنسخة أقدم }
  if InstalledInfo('9CC19952-AF5C-41B5-B7B2-C7CDAC068A53', Name, Ver) then
  begin
    OwnNum := VersionNum(Ver);
    NewNum := VersionNum('{#Version}');
    if (OwnNum > 0) and (NewNum > 0) and (NewNum < OwnNum) then
      if MsgBox('اللي على الجهاز دلوقتي أحدث (v' + IntToStr(OwnNum) + ')، والتثبيت ده هيرجع بيك لنسخة أقدم (v' + IntToStr(NewNum) + ') ويشيل ملفات اللي قبله ويحل محله. البيانات والإعدادات والأرشيف مش هيتمسوا.' + #13#10 + #13#10 + 'أكمل الرجوع للنسخة الأقدم؟',
        mbConfirmation, MB_YESNO) <> IDYES then
      begin
        Result := False;
        Exit;
      end;
  end;
  { نوع مختلف على الجهاز: تنبيه باسمه ورقمه، ومش بنشيله من نفسنا }
  Others := '';
  if InstalledInfo('8F3A2C41-6B7D-4E19-9A52-1C4D8E7F0B31', Name, Ver) then
    Others := Others + #13#10 + '- A2R SYSTEM (يوزر الموظفين)' + Ver;
  if InstalledInfo('5D91E8A7-2F44-4C6B-BE03-7A19C5D62E48', Name, Ver) then
    Others := Others + #13#10 + '- A2R SYSTEM Supervisor (المشرف)' + Ver;
  if Others <> '' then
    if MsgBox('لقيت على الجهاز نوع مختلف من A2R SYSTEM:' + Others + #13#10 + #13#10 +
      'التثبيت ده هيقعد جنبه ومش هيشيله. البيانات والإعدادات مشتركة بينهم، فما تشغّلش الاتنين في نفس الوقت.' + #13#10 + #13#10 + 'أكمل التثبيت جنبه؟',
      mbConfirmation, MB_YESNO) <> IDYES then
      Result := False;
end;
