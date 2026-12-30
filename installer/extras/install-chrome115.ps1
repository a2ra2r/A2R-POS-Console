# Google Chrome 115.0.5790.102 (64-bit), OFFLINE payload bundled in setup.
# Official Chrome for Testing build of the exact version (Google no longer
# serves the old consumer installer). Per-user, no admin, no auto-update.
# Note: Chrome for Testing shows a yellow "only for automated testing" bar
# and gets no security updates - that is the trade-off for the custom
# paper-size feature in 115. No internet needed on the device.
$ErrorActionPreference = 'Stop'
try {
  $version = '115.0.5790.102'
  $dest = Join-Path $env:LOCALAPPDATA 'Programs\Google Chrome 115'
  $exe = Join-Path $dest 'chrome.exe'
  if ((Test-Path $exe) -and (Get-Item $exe).VersionInfo.ProductVersion -eq $version) {
    Write-Host "Chrome $version already installed for this user."; exit 0
  }
  $zip = Join-Path $PSScriptRoot 'payload\chrome-win64.zip'
  $hashFile = "$zip.sha256"
  if (-not (Test-Path $zip)) { throw 'Bundled Chrome payload is missing from setup.' }
  if (Test-Path $hashFile) {
    $want = (Get-Content $hashFile -Raw).Trim().ToLower()
    $got = (Get-FileHash $zip -Algorithm SHA256).Hash.ToLower()
    if ($got -ne $want) { throw 'Bundled Chrome payload hash mismatch - stopping.' }
  }
  # Close only this Chrome 115 if it is running, so files can be replaced.
  Get-Process chrome -ErrorAction SilentlyContinue |
    Where-Object { $_.Path -eq $exe } | Stop-Process -Force -ErrorAction SilentlyContinue
  $stage = Join-Path $env:TEMP "chrome-$version-stage"
  if (Test-Path $stage) { Remove-Item $stage -Recurse -Force }
  Expand-Archive -Path $zip -DestinationPath $stage -Force
  $src = Join-Path $stage 'chrome-win64'
  if (-not (Test-Path (Join-Path $src 'chrome.exe'))) { throw 'Chrome package is incomplete.' }
  if (Test-Path $dest) { Remove-Item $dest -Recurse -Force }
  New-Item -ItemType Directory -Force (Split-Path $dest) | Out-Null
  Move-Item $src $dest
  Remove-Item $stage -Recurse -Force -ErrorAction SilentlyContinue
  $ws = New-Object -ComObject WScript.Shell
  foreach ($dir in @([Environment]::GetFolderPath('Desktop'), (Join-Path $env:APPDATA 'Microsoft\Windows\Start Menu\Programs'))) {
    $lnk = $ws.CreateShortcut((Join-Path $dir 'Google Chrome 115.lnk'))
    $lnk.TargetPath = $exe; $lnk.WorkingDirectory = $dest
    $lnk.Description = "Google Chrome $version"; $lnk.Save()
  }
  Write-Host "Chrome $version installed offline for this user: $dest"
} catch {
  Write-Host "Chrome install failed: $($_.Exception.Message)" -ForegroundColor Red
  Read-Host 'Press Enter to close'
  exit 1
}
