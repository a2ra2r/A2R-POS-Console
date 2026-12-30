# Xprinter XP-80T driver + custom paper size 90x57 mm, OFFLINE payload
# bundled in setup at build time. Only component that asks for admin.
# No internet needed on the device.
$ErrorActionPreference = 'Stop'
try {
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
    $setup = Join-Path $PSScriptRoot 'payload\printer\XPrinterDriverSetup.exe'
    if (-not (Test-Path $setup)) { throw 'Bundled printer driver payload is missing from setup.' }
    $hashFile = "$setup.sha256"
    if (Test-Path $hashFile) {
      $want = (Get-Content $hashFile -Raw).Trim().ToLower()
      $got = (Get-FileHash $setup -Algorithm SHA256).Hash.ToLower()
      if ($got -ne $want) { throw 'Bundled printer driver hash mismatch - stopping.' }
    }
    Write-Host 'Running bundled Xprinter driver setup: choose Windows, USB, XP-80C, Install Now.'
    Start-Process $setup -Wait
    $printer = Get-XpPrinter
  }
  $formName = '90x57'
  Add-Type -Namespace A2R -Name PrintForms -MemberDefinition @'
[System.Runtime.InteropServices.DllImport("winspool.drv", CharSet=System.Runtime.InteropServices.CharSet.Unicode, SetLastError=true)]
public static extern bool AddFormW(string pName, int Level, ref FORM_INFO_1 pForm);
[System.Runtime.InteropServices.DllImport("winspool.drv", CharSet=System.Runtime.InteropServices.CharSet.Unicode, SetLastError=true)]
public static extern bool DeleteFormW(string pName, string pFormName);
[System.Runtime.InteropServices.StructLayout(System.Runtime.InteropServices.LayoutKind.Sequential, CharSet=System.Runtime.InteropServices.CharSet.Unicode)]
public struct FORM_INFO_1 { public int Flags; public string pName; public SIZE Size; public RECT ImageableArea; }
[System.Runtime.InteropServices.StructLayout(System.Runtime.InteropServices.LayoutKind.Sequential)]
public struct SIZE { public int cx; public int cy; }
[System.Runtime.InteropServices.StructLayout(System.Runtime.InteropServices.LayoutKind.Sequential)]
public struct RECT { public int left; public int top; public int right; public int bottom; }
'@
  $form = New-Object A2R.PrintForms+FORM_INFO_1
  $form.Flags = 0; $form.pName = $formName
  $form.Size = New-Object A2R.PrintForms+SIZE
  $form.Size.cx = 90000; $form.Size.cy = 57000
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
    Read-Host 'Press Enter to close'
  }
} catch {
  Write-Host "Printer install failed: $($_.Exception.Message)" -ForegroundColor Red
  Read-Host 'Press Enter to close'
  exit 1
}
