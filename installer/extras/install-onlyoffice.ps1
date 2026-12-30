# ONLYOFFICE Desktop Editors (Excel alternative), OFFLINE payload
# bundled in setup at build time. No internet, licence or account needed
# on the device. Its own installer asks for admin for itself only;
# the console install/update stays per-user without admin.
$ErrorActionPreference = 'Stop'
try {
  $setup = Join-Path $PSScriptRoot 'payload\onlyoffice\DesktopEditors_x64.exe'
  $hashFile = "$setup.sha256"
  if (-not (Test-Path $setup)) { throw 'Bundled ONLYOFFICE payload is missing from setup.' }
  if (-not (Test-Path $hashFile)) { throw 'Bundled ONLYOFFICE hash is missing from setup.' }
  $want = (Get-Content $hashFile -Raw).Trim().ToLower()
  $got = (Get-FileHash $setup -Algorithm SHA256).Hash.ToLower()
  if ($got -ne $want) { throw 'ONLYOFFICE payload SHA256 mismatch - stopping.' }
  Write-Host 'Installing ONLYOFFICE Desktop Editors from the bundled offline payload...'
  $p = Start-Process $setup -ArgumentList '/SP-','/VERYSILENT','/SUPPRESSMSGBOXES','/NORESTART' -Wait -PassThru
  if ($p.ExitCode -ne 0) { throw "ONLYOFFICE setup finished with code $($p.ExitCode)." }
  Write-Host 'ONLYOFFICE installed. It opens xlsx files offline, no licence needed.'
} catch {
  Write-Host "ONLYOFFICE install failed: $($_.Exception.Message)" -ForegroundColor Red
  Read-Host 'Press Enter to close'
  exit 1
}
