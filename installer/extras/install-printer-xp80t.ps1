# Xprinter XP-80T driver + custom paper size 90x57 mm.
# This is the only optional component that asks for admin (printer drivers
# are machine-wide). It elevates itself once; the rest of setup stays
# per-user with no admin.
$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
  Write-Host 'Printer driver needs admin once - asking Windows...'
  $p = Start-Process powershell.exe -Verb RunAs -Wait -PassThru -ArgumentList @(
    '-NoProfile','-ExecutionPolicy','Bypass','-File',"`"$PSCommandPath`"")
  exit $p.ExitCode
}

function Get-XpPrinter {
  Get-Printer -ErrorAction SilentlyContinue |
    Where-Object { $_.Name -match 'XP-80|XP 80|Xprinter|POS-80|POS80' } |
    Select-Object -First 1
}

$printer = Get-XpPrinter
if (-not $printer) {
  # Official Xprinter driver setup (V7.77). If the direct file is blocked,
  # open the official download page so the driver can be fetched manually,
  # then this script still adds the 90x57 form afterwards on a re-run.
  $zip = Join-Path $env:TEMP 'XPrinter-Driver-Setup-V7.77.zip'
  $urls = @(
    'https://www.xprintertech.com/download/XP-58IIH%20Driver%20Setup%20V7.77.zip',
    'https://www.xprinter.net/Download_Details/3.html'
  )
  $got = $false
  foreach ($u in $urls) {
    try {
      Write-Host "Downloading Xprinter driver..."
      Invoke-WebRequest -Uri $u -OutFile $zip -UseBasicParsing -Headers @{ 'User-Agent' = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)' }
      if ((Get-Item $zip).Length -gt 100KB) { $got = $true; break }
    } catch { Write-Host "Download failed from $u" }
  }
  if ($got) {
    $dir = Join-Path $env:TEMP 'XPrinter-Driver-V7.77'
    if (Test-Path $dir) { Remove-Item $dir -Recurse -Force }
    try { Expand-Archive -Path $zip -DestinationPath $dir -Force } catch { }
    $setup = Get-ChildItem $dir -Recurse -Filter '*.exe' -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($setup) {
      Write-Host 'Running Xprinter driver setup: choose Windows, USB, XP-80C, Install Now.'
      Start-Process $setup.FullName -Wait
    }
  } else {
    Write-Host 'Could not download the driver automatically. Opening the official Xprinter download page.'
    Start-Process 'https://www.xprinter.net/Download_Details/3.html'
  }
  $printer = Get-XpPrinter
}

# Custom form 90 x 57 mm (width x height), available to every printer.
$formName = '90x57'
try {
  $forms = Get-CimInstance -Namespace root/cimv2 -ClassName Win32_PrintJob -ErrorAction SilentlyContinue
} catch { }
# AddForm through the print spooler API (winspool.drv), sizes in 1/1000 mm.
Add-Type -Namespace A2R -Name PrintForms -MemberDefinition @'
[System.Runtime.InteropServices.DllImport("winspool.drv", CharSet=System.Runtime.InteropServices.CharSet.Unicode, SetLastError=true)]
public static extern bool AddFormW(string pName, int Level, ref FORM_INFO_1 pForm);
[System.Runtime.InteropServices.DllImport("winspool.drv", CharSet=System.Runtime.InteropServices.CharSet.Unicode, SetLastError=true)]
public static extern bool DeleteFormW(string pName, string pFormName);
[System.Runtime.InteropServices.StructLayout(System.Runtime.InteropServices.LayoutKind.Sequential, CharSet=System.Runtime.InteropServices.CharSet.Unicode)]
public struct FORM_INFO_1 {
  public int Flags;
  public string pName;
  public SIZE Size;
  public RECT ImageableArea;
}
[System.Runtime.InteropServices.StructLayout(System.Runtime.InteropServices.LayoutKind.Sequential)]
public struct SIZE { public int cx; public int cy; }
[System.Runtime.InteropServices.StructLayout(System.Runtime.InteropServices.LayoutKind.Sequential)]
public struct RECT { public int left; public int top; public int right; public int bottom; }
'@
$form = New-Object A2R.PrintForms+FORM_INFO_1
$form.Flags = 0
$form.pName = $formName
$form.Size = New-Object A2R.PrintForms+SIZE
$form.Size.cx = 90000   # 90 mm
$form.Size.cy = 57000   # 57 mm
$form.ImageableArea = New-Object A2R.PrintForms+RECT
$form.ImageableArea.left = 0; $form.ImageableArea.top = 0
$form.ImageableArea.right = 90000; $form.ImageableArea.bottom = 57000
[void][A2R.PrintForms]::DeleteFormW($null, $formName)
if ([A2R.PrintForms]::AddFormW($null, 1, [ref]$form)) {
  Write-Host "Custom paper size $formName (90x57 mm) added."
} else {
  Write-Host "Could not add custom paper size $formName (error $([Runtime.InteropServices.Marshal]::GetLastWin32Error()))."
}

if ($printer) {
  try {
    Set-PrintConfiguration -PrinterName $printer.Name -PaperSize $formName -ErrorAction Stop
    Write-Host "Printer '$($printer.Name)' default paper size set to $formName."
  } catch {
    Write-Host "Paper size $formName is added; pick it once in '$($printer.Name)' printing preferences if it is not the default yet."
  }
} else {
  Write-Host 'Driver setup did not create the XP-80 printer yet. Connect the printer by USB, finish the Xprinter setup (XP-80C), then run this component again - the 90x57 size is already added.'
}
