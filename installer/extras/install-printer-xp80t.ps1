<#
  Install-A2R-Printer.ps1
  Installs the clean XP-80C driver (offline, from .\driver\XP80C.inf),
  creates the printer "A2R SYSTEM" on USB001 (or the first USB port),
  creates the 57x90 form (57 mm width x 90 mm length) and tries to set
  it as the printer default paper. The driver GPD already defaults to
  "57 x 90 mm", so the paper default does not depend on the form step.

  Administrator rights are requested once, for the printer driver only.
  Nothing is downloaded. No other printer/driver is touched.
  Use -NoPause when calling from another installer.
#>
param([switch]$NoPause)

$ErrorActionPreference = 'Continue'
$PrinterName = 'A2R SYSTEM'
$DriverName  = 'XP-80C'
$FormName    = '57x90'
$Root        = Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Path) 'printer'
$InfPath     = Join-Path $Root 'driver\XP80C.inf'
$LogPath     = Join-Path $Root 'Install-A2R-Printer.log'

function Log([string]$Msg) {
    $line = ('{0}  {1}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $Msg)
    Write-Host $line
    try { Add-Content -LiteralPath $LogPath -Value $line -Encoding UTF8 -ErrorAction Stop } catch { }
}
function Finish([int]$Code) {
    Log ("انتهى بكود: {0}" -f $Code)
    if (-not $NoPause) { Read-Host 'اضغط Enter للإغلاق' | Out-Null }
    exit $Code
}

# --- request administrator rights once (printer driver install needs it) ---
$identity  = [Security.Principal.WindowsIdentity]::GetCurrent()
$principal = New-Object Security.Principal.WindowsPrincipal($identity)
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host 'هيطلب صلاحية مسؤول (أدمن) مرة واحدة عشان تعريف البرنتر بس...'
    $args = '-NoProfile -ExecutionPolicy Bypass -File "{0}"' -f $MyInvocation.MyCommand.Path
    if ($NoPause) { $args += ' -NoPause' }
    try {
        $p = Start-Process -FilePath 'powershell.exe' -ArgumentList $args -Verb RunAs -Wait -PassThru -ErrorAction Stop
        exit $p.ExitCode
    } catch {
        Write-Host ('اترفضت صلاحية الأدمن أو فشل التشغيل: {0}' -f $_.Exception.Message)
        if (-not $NoPause) { Read-Host 'اضغط Enter للإغلاق' | Out-Null }
        exit 3
    }
}

Log '=== تثبيت برنتر A2R SYSTEM (تعريف XP-80C) ==='
if (-not (Test-Path -LiteralPath $InfPath)) {
    Log ('ملف التعريف مش موجود: {0}' -f $InfPath); Finish 1
}


# --- decode bundled driver DLLs (stored base64 in the repo) + verify hashes ---
foreach ($dll in 'XP80C.DLL','XP80RES.DLL') {
    $b64Path = Join-Path $Root ("driver\" + $dll + ".b64")
    $dllPath = Join-Path $Root ("driver\" + $dll)
    if ((Test-Path -LiteralPath $b64Path) -and -not (Test-Path -LiteralPath $dllPath)) {
        try {
            [IO.File]::WriteAllBytes($dllPath, [Convert]::FromBase64String((Get-Content -LiteralPath $b64Path -Raw)))
        } catch { Log ('فشل فك ملف التعريف {0}: {1}' -f $dll, $_.Exception.Message); Finish 1 }
    }
}
$sumsPath = Join-Path $Root 'SHA256SUMS.txt'
if (Test-Path -LiteralPath $sumsPath) {
    foreach ($line in Get-Content -LiteralPath $sumsPath) {
        if ($line -match '^([0-9a-f]{64})\s+(.+)$') {
            $want = $Matches[1]; $rel = $Matches[2].Trim() -replace '/', '\'
            if ($rel -like 'Install-A2R-Printer*') { continue }
            $f = Join-Path $Root $rel
            if (-not (Test-Path -LiteralPath $f)) { Log ('ملف ناقص من حزمة البرنتر: {0}' -f $rel); Finish 1 }
            $got = (Get-FileHash -LiteralPath $f -Algorithm SHA256).Hash.ToLower()
            if ($got -ne $want) { Log ('بصمة ملف البرنتر مش مطابقة: {0} — وقفت.' -f $rel); Finish 1 }
        }
    }
    Log 'بصمات ملفات حزمة البرنتر مطابقة.'
}

# --- print spooler must be running ---
try {
    $spooler = Get-Service -Name Spooler -ErrorAction Stop
    if ($spooler.Status -ne 'Running') { Start-Service Spooler -ErrorAction Stop; Log 'اتشغلت خدمة الطباعة (Spooler).' }
} catch { Log ('تحذير: مش قادر أشغل خدمة الطباعة: {0}' -f $_.Exception.Message) }

# --- install the driver ---
$driver = Get-PrinterDriver -Name $DriverName -ErrorAction SilentlyContinue
if ($driver) {
    Log 'تعريف XP-80C موجود أصلًا على الجهاز، هكمل من غير إعادة تثبيته.'
    Log 'تنبيه: لو التعريف القديم مش من الحزمة دي، افتراضي 57x90 من الـ GPD ممكن ميتطبقش؛ خطوة الفورم تحت هتظبط المقاس برضو. لو عايز النضيف: شيل البرنترات القديمة والتعريف من printmanagement.msc وشغل السكربت تاني.'
} else {
    $installed = $false
    try {
        Add-PrinterDriver -Name $DriverName -InfPath $InfPath -ErrorAction Stop
        $installed = $true; Log 'اتثبت التعريف بـ Add-PrinterDriver.'
    } catch {
        Log ('Add-PrinterDriver فشل: {0}' -f $_.Exception.Message)
        Log 'هجرب pnputil لتجهيز التعريف في مخزن التعريفات...'
        & pnputil.exe /add-driver $InfPath /install 2>&1 | ForEach-Object { Log ('pnputil: {0}' -f $_) }
        $staged = Get-ChildItem -Path (Join-Path $env:SystemRoot 'System32\DriverStore\FileRepository') -Recurse -Filter 'XP80C.inf' -ErrorAction SilentlyContinue |
                  Sort-Object LastWriteTime -Descending | Select-Object -First 1
        if ($staged) {
            try {
                Add-PrinterDriver -Name $DriverName -InfPath $staged.FullName -ErrorAction Stop
                $installed = $true; Log ('اتثبت التعريف من النسخة المجهزة: {0}' -f $staged.FullName)
            } catch { Log ('Add-PrinterDriver من النسخة المجهزة فشل: {0}' -f $_.Exception.Message) }
        }
    }
    if (-not $installed) {
        Log 'هجرب printui كآخر محاولة...'
        & rundll32.exe printui.dll,PrintUIEntry /ia /m $DriverName /h 'x64' /v 'Type 3 - User Mode' /f $InfPath
        Start-Sleep -Seconds 2
    }
    $driver = Get-PrinterDriver -Name $DriverName -ErrorAction SilentlyContinue
    if (-not $driver) {
        Log 'فشل تثبيت تعريف XP-80C. لو ويندوز سأل عن الثقة في التعريف وافق وحاول تاني، واتأكد إن الجهاز ويندوز 64-bit.'
        Finish 1
    }
    Log 'تعريف XP-80C جاهز.'
}

# --- pick the USB port: USB001 first, otherwise first available USB port ---
$usbPorts = @(Get-PrinterPort -ErrorAction SilentlyContinue |
              Where-Object { $_.Name -match '^USB\d+$' } |
              Sort-Object Name | ForEach-Object { $_.Name })
if ($usbPorts.Count -eq 0) {
    Log 'التعريف اتثبت، بس مفيش بورت USB للطباعة على الجهاز دلوقتي.'
    Log 'وصّل البرنتر بالـ USB وشغلها، واستنى ثواني، وشغل السكربت تاني عشان ينشئ طابعة A2R SYSTEM.'
    Finish 2
}
$port = if ($usbPorts -contains 'USB001') { 'USB001' } else { $usbPorts[0] }
Log ('البورت المستخدم: {0} (المتاح: {1})' -f $port, ($usbPorts -join ', '))

# --- create / update the printer queue ---
$printer = Get-Printer -Name $PrinterName -ErrorAction SilentlyContinue
try {
    if ($printer) {
        Set-Printer -Name $PrinterName -DriverName $DriverName -PortName $port -ErrorAction Stop
        Log 'طابعة A2R SYSTEM كانت موجودة، اتظبطت على تعريف XP-80C والبورت المختار.'
    } else {
        Add-Printer -Name $PrinterName -DriverName $DriverName -PortName $port -ErrorAction Stop
        Log 'اتنشئت طابعة A2R SYSTEM.'
    }
} catch {
    Log ('فشل إنشاء/تظبيط الطابعة: {0}' -f $_.Exception.Message); Finish 1
}

# --- create the 57x90 form (57 mm width x 90 mm length) ---
$formOk = $false
try {
    Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public static class A2RPrinterForm {
    [StructLayout(LayoutKind.Sequential)]
    public struct SIZE { public int cx; public int cy; }
    [StructLayout(LayoutKind.Sequential)]
    public struct RECT { public int left; public int top; public int right; public int bottom; }
    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
    public struct FORM_INFO_1 {
        public uint Flags;
        [MarshalAs(UnmanagedType.LPWStr)] public string pName;
        public SIZE Size;
        public RECT ImageableArea;
    }
    [DllImport("winspool.drv", CharSet = CharSet.Unicode, SetLastError = true)]
    public static extern bool OpenPrinter(string pPrinterName, out IntPtr phPrinter, IntPtr pDefault);
    [DllImport("winspool.drv", SetLastError = true)]
    public static extern bool ClosePrinter(IntPtr hPrinter);
    [DllImport("winspool.drv", CharSet = CharSet.Unicode, SetLastError = true)]
    public static extern bool AddForm(IntPtr hPrinter, uint Level, ref FORM_INFO_1 pForm);
    [DllImport("winspool.drv", CharSet = CharSet.Unicode, SetLastError = true)]
    public static extern bool DeleteForm(IntPtr hPrinter, string pFormName);
    public static int EnsureForm(string printerName, string formName, int widthThousandthsMm, int lengthThousandthsMm) {
        IntPtr h;
        if (!OpenPrinter(printerName, out h, IntPtr.Zero)) return Marshal.GetLastWin32Error();
        try {
            FORM_INFO_1 f = new FORM_INFO_1();
            f.Flags = 0; // FORM_USER
            f.pName = formName;
            f.Size.cx = widthThousandthsMm;
            f.Size.cy = lengthThousandthsMm;
            f.ImageableArea.left = 0;
            f.ImageableArea.top = 0;
            f.ImageableArea.right = widthThousandthsMm;
            f.ImageableArea.bottom = lengthThousandthsMm;
            if (AddForm(h, 1, ref f)) return 0;
            int err = Marshal.GetLastWin32Error();
            // Form already exists (possibly with another size): replace it.
            if (DeleteForm(h, formName) && AddForm(h, 1, ref f)) return 0;
            return err;
        } finally { ClosePrinter(h); }
    }
}
'@ -ErrorAction Stop
    $rc = [A2RPrinterForm]::EnsureForm($PrinterName, $FormName, 57000, 90000)
    if ($rc -eq 0) { $formOk = $true; Log 'اتعمل فورم 57x90 (عرض 57 مم × طول 90 مم).' }
    else { Log ('تحذير: إنشاء فورم 57x90 رجع خطأ ويندوز رقم {0}. افتراضي التعريف نفسه 57 x 90 mm لسه شغال.' -f $rc) }
} catch {
    Log ('تحذير: خطوة فورم 57x90 فشلت: {0}. افتراضي التعريف نفسه 57 x 90 mm لسه شغال.' -f $_.Exception.Message)
}

# --- try to set 57x90 as the printer default paper via print ticket ---
try {
    $ticket = @'
<?xml version="1.0" encoding="UTF-8"?>
<psf:PrintTicket xmlns:psf="http://schemas.microsoft.com/windows/2003/08/printing/printschemaframework" xmlns:psk="http://schemas.microsoft.com/windows/2003/08/printing/printschemakeywords" version="1">
  <psf:Feature name="psk:PageMediaSize">
    <psf:Option name="psk:CustomMediaSize">
      <psf:ScoredProperty name="psk:MediaSizeWidth"><psf:Value>57000</psf:Value></psf:ScoredProperty>
      <psf:ScoredProperty name="psk:MediaSizeHeight"><psf:Value>90000</psf:Value></psf:ScoredProperty>
    </psf:Option>
  </psf:Feature>
  <psf:Feature name="psk:PageOrientation">
    <psf:Option name="psk:Portrait"/>
  </psf:Feature>
</psf:PrintTicket>
'@
    Set-PrintConfiguration -PrinterName $PrinterName -PrintTicketXml $ticket -ErrorAction Stop
    Log 'اتظبط مقاس الورق الافتراضي للطابعة على 57x90 (PrintTicket).'
} catch {
    Log ('تنبيه: تظبيط المقاس بـ PrintTicket منفعش: {0}. افتراضي التعريف (GPD) هو 57 x 90 mm أصلًا.' -f $_.Exception.Message)
}

# --- report the result ---
try {
    $p = Get-Printer -Name $PrinterName -ErrorAction Stop
    Log ('النتيجة: الطابعة "{0}" | التعريف "{1}" | البورت "{2}"' -f $p.Name, $p.DriverName, $p.PortName)
    $cfg = Get-PrintConfiguration -PrinterName $PrinterName -ErrorAction SilentlyContinue
    if ($cfg) { Log ('إعدادات الطباعة الحالية: PaperSize={0}' -f $cfg.PaperSize) }
} catch { Log ('تحذير: مقدرتش أقرأ النتيجة النهائية: {0}' -f $_.Exception.Message) }
Log 'خلصنا. جرّب طباعة صفحة اختبار من إعدادات الطابعة واتأكد إن المقاس 57 x 90 mm.'
Finish 0
