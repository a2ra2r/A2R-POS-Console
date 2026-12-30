# ONLYOFFICE Desktop Editors (Excel alternative), OFFLINE portable zip
# bundled in setup at build time. No internet, licence or account needed
# on the device, and NO admin: the official zip is simply unpacked into
# the current user's Programs folder (the exe installer is machine-wide
# and asks for admin, so it is not used).
$ErrorActionPreference = 'Stop'
try {
  $zip = Join-Path $PSScriptRoot 'payload\onlyoffice\DesktopEditors_x64.zip'
  $hashFile = "$zip.sha256"
  if (-not (Test-Path $zip)) { throw 'Bundled ONLYOFFICE payload is missing from setup.' }
  if (-not (Test-Path $hashFile)) { throw 'Bundled ONLYOFFICE hash is missing from setup.' }
  $want = (Get-Content $hashFile -Raw).Trim().ToLower()
  $got = (Get-FileHash $zip -Algorithm SHA256).Hash.ToLower()
  if ($got -ne $want) { throw 'ONLYOFFICE payload SHA256 mismatch - stopping.' }
  $dest = Join-Path $env:LOCALAPPDATA 'Programs\ONLYOFFICE Desktop Editors'
  $stage = "$dest.new"
  if (Test-Path $stage) { Remove-Item $stage -Recurse -Force }
  New-Item -ItemType Directory -Force $stage | Out-Null
  Write-Host 'Installing ONLYOFFICE for the current user (no admin)...'
  Expand-Archive -LiteralPath $zip -DestinationPath $stage -Force
  $exe = Get-ChildItem $stage -Recurse -File -Filter 'DesktopEditors.exe' | Select-Object -First 1
  if (-not $exe) { throw 'DesktopEditors.exe not found inside the ONLYOFFICE zip.' }
  # Flatten: if the zip wraps everything in one folder, use that folder.
  $root = $exe.Directory.FullName
  # Close a running ONLYOFFICE from this install folder first, or the
  # update fails on locked files (same as Chrome 115 script).
  $oldExe = Join-Path $dest 'DesktopEditors.exe'
  Get-Process -Name 'DesktopEditors' -ErrorAction SilentlyContinue |
    Where-Object { $_.Path -eq $oldExe } | Stop-Process -Force -ErrorAction SilentlyContinue
  Start-Sleep -Milliseconds 500
  if (Test-Path $dest) { Remove-Item $dest -Recurse -Force }
  Move-Item $root $dest
  if (Test-Path $stage) { Remove-Item $stage -Recurse -Force -ErrorAction SilentlyContinue }
  $exePath = Join-Path $dest 'DesktopEditors.exe'
  if (-not (Test-Path $exePath)) { throw 'ONLYOFFICE install folder is incomplete.' }
  # Desktop + Start-menu shortcuts for this user only.
  $ws = New-Object -ComObject WScript.Shell
  foreach ($dir in @([Environment]::GetFolderPath('Desktop'), [Environment]::GetFolderPath('Programs'))) {
    $lnk = $ws.CreateShortcut((Join-Path $dir 'ONLYOFFICE Desktop Editors.lnk'))
    $lnk.TargetPath = $exePath
    $lnk.WorkingDirectory = $dest
    $lnk.IconLocation = "$exePath,0"
    $lnk.Save()
  }
  # Offer it in "Open with" for spreadsheets, and become the xlsx/xls
  # handler only when the user has no handler chosen yet (never steal
  # the default from an installed Excel).
  $progId = 'ONLYOFFICE.DesktopEditors.Sheet'
  $classes = 'HKCU:\Software\Classes'
  New-Item -Path "$classes\$progId\shell\open\command" -Force | Out-Null
  Set-ItemProperty -Path "$classes\$progId" -Name '(default)' -Value 'ONLYOFFICE Spreadsheet'
  New-Item -Path "$classes\$progId\DefaultIcon" -Force | Out-Null
  Set-ItemProperty -Path "$classes\$progId\DefaultIcon" -Name '(default)' -Value "`"$exePath`",0"
  Set-ItemProperty -Path "$classes\$progId\shell\open\command" -Name '(default)' -Value "`"$exePath`" `"%1`""
  foreach ($ext in '.xlsx','.xls','.csv','.ods') {
    New-Item -Path "$classes\$ext\OpenWithProgids" -Force | Out-Null
    Set-ItemProperty -Path "$classes\$ext\OpenWithProgids" -Name $progId -Value ''
    $userChoice = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\FileExts\$ext\UserChoice"
    $current = $null
    try { $current = (Get-ItemProperty -Path "$classes\$ext" -Name '(default)' -ErrorAction Stop).'(default)' } catch {}
    # Machine-wide handler too: Excel installed for all users registers in
    # HKLM, and a HKCU default would override it even with no UserChoice.
    $machine = $null
    try { $machine = (Get-ItemProperty -Path "HKLM:\Software\Classes\$ext" -Name '(default)' -ErrorAction Stop).'(default)' } catch {}
    if (-not (Test-Path $userChoice) -and [string]::IsNullOrEmpty($current) -and [string]::IsNullOrEmpty($machine)) {
      Set-ItemProperty -Path "$classes\$ext" -Name '(default)' -Value $progId
    }
  }
  Write-Host 'ONLYOFFICE installed for this user, no admin. It opens xlsx files offline, no licence needed.'
} catch {
  Write-Host "ONLYOFFICE install failed: $($_.Exception.Message)" -ForegroundColor Red
  Read-Host 'Press Enter to close'
  exit 1
}
