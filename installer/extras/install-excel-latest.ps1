# Latest Microsoft Excel (Microsoft 365, Excel only), OFFLINE payload
# bundled in setup at build time. No internet needed on the device.
# Needs a Microsoft 365 / Office licence to activate; Office setup itself
# may ask for admin. Updates are disabled in the config (offline devices).
$ErrorActionPreference = 'Stop'
try {
  $src = Join-Path $PSScriptRoot 'payload\excel'
  $setup = Join-Path $src 'setup.exe'
  if (-not (Test-Path $setup)) { throw 'Bundled Excel payload is missing from setup.' }
  if (-not (Test-Path (Join-Path $src 'Office'))) { throw 'Bundled Excel Office files are missing from setup.' }
  $sig = Get-AuthenticodeSignature $setup
  if ($sig.Status -ne 'Valid' -or $sig.SignerCertificate.Subject -notmatch 'Microsoft Corporation') {
    throw 'Excel setup signature is not valid Microsoft - stopping.'
  }
  $config = Join-Path $env:TEMP 'a2r-excel-only.xml'
  @"
<Configuration>
  <Add OfficeClientEdition="64" Channel="Current" SourcePath="$src">
    <Product ID="O365ProPlusRetail">
      <Language ID="ar-eg" />
      <ExcludeApp ID="Access" /><ExcludeApp ID="Groove" />
      <ExcludeApp ID="Lync" /><ExcludeApp ID="OneDrive" />
      <ExcludeApp ID="OneNote" /><ExcludeApp ID="Outlook" />
      <ExcludeApp ID="PowerPoint" /><ExcludeApp ID="Publisher" />
      <ExcludeApp ID="Teams" /><ExcludeApp ID="Word" />
    </Product>
  </Add>
  <Updates Enabled="FALSE" />
  <Display Level="Full" AcceptEULA="TRUE" />
  <Property Name="FORCEAPPSHUTDOWN" Value="FALSE" />
</Configuration>
"@ | Set-Content -Path $config -Encoding UTF8
  Write-Host 'Installing Excel only from the bundled offline payload...'
  $p = Start-Process $setup -ArgumentList '/configure',"`"$config`"" -Wait -PassThru
  if ($p.ExitCode -ne 0) { throw "Excel setup finished with code $($p.ExitCode)." }
  Write-Host 'Excel installed. Open Excel once and sign in with the licensed Microsoft account to activate.'
} catch {
  Write-Host "Excel install failed: $($_.Exception.Message)" -ForegroundColor Red
  Read-Host 'Press Enter to close'
  exit 1
}
