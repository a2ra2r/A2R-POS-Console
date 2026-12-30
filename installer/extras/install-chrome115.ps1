# Google Chrome 115.0.5790.102 (64-bit) for the current user only.
# Google no longer serves the old consumer installer, so this uses Google's
# official Chrome for Testing build of the exact same version. It installs
# per-user (no admin), does not auto-update, and keeps the custom paper
# size feature Ahmed needs. Needs internet once.
$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$version = '115.0.5790.102'
$dest = Join-Path $env:LOCALAPPDATA 'Programs\Google Chrome 115'
$exe = Join-Path $dest 'chrome.exe'
if (Test-Path $exe) {
  $v = (Get-Item $exe).VersionInfo.ProductVersion
  if ($v -eq $version) { Write-Host "Chrome $version already installed for this user."; exit 0 }
}
$zip = Join-Path $env:TEMP "chrome-$version-win64.zip"
$url = "https://storage.googleapis.com/chrome-for-testing-public/$version/win64/chrome-win64.zip"
Write-Host "Downloading Google Chrome $version (64-bit)..."
Invoke-WebRequest -Uri $url -OutFile $zip -UseBasicParsing
$stage = Join-Path $env:TEMP "chrome-$version-stage"
if (Test-Path $stage) { Remove-Item $stage -Recurse -Force }
Expand-Archive -Path $zip -DestinationPath $stage -Force
$src = Join-Path $stage 'chrome-win64'
if (-not (Test-Path (Join-Path $src 'chrome.exe'))) { throw 'Chrome package is incomplete.' }
if (Test-Path $dest) { Remove-Item $dest -Recurse -Force }
New-Item -ItemType Directory -Force (Split-Path $dest) | Out-Null
Move-Item $src $dest
Remove-Item $zip -Force -ErrorAction SilentlyContinue
Remove-Item $stage -Recurse -Force -ErrorAction SilentlyContinue
# Shortcuts for the current user only.
$ws = New-Object -ComObject WScript.Shell
foreach ($dir in @([Environment]::GetFolderPath('Desktop'), (Join-Path $env:APPDATA 'Microsoft\Windows\Start Menu\Programs'))) {
  $lnk = $ws.CreateShortcut((Join-Path $dir 'Google Chrome 115.lnk'))
  $lnk.TargetPath = $exe
  $lnk.WorkingDirectory = $dest
  $lnk.Description = "Google Chrome $version"
  $lnk.Save()
}
Write-Host "Chrome $version installed for this user: $dest"
