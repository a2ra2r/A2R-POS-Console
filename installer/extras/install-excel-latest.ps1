# Latest Microsoft Excel (Microsoft 365 Apps, Current Channel, Excel only)
# through Microsoft's official Office Deployment Tool. Needs internet and a
# Microsoft 365 / Office licence to activate. Office setup itself may ask
# for admin; the console install stays per-user either way.
$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$dir = Join-Path $env:TEMP 'A2R-Excel-ODT'
New-Item -ItemType Directory -Force $dir | Out-Null

Write-Host 'Downloading the latest Office Deployment Tool from Microsoft...'
$page = Invoke-WebRequest -Uri 'https://www.microsoft.com/en-us/download/details.aspx?id=49117' -UseBasicParsing
$m = [regex]::Match($page.Content, 'https://download\.microsoft\.com/download/[a-z0-9\-/]+/officedeploymenttool_[0-9\-]+\.exe')
if (-not $m.Success) { throw 'Could not find the Office Deployment Tool download on Microsoft page.' }
$odt = Join-Path $dir 'officedeploymenttool.exe'
Invoke-WebRequest -Uri $m.Value -OutFile $odt -UseBasicParsing
$sig = Get-AuthenticodeSignature $odt
if ($sig.Status -ne 'Valid' -or $sig.SignerCertificate.Subject -notmatch 'Microsoft Corporation') {
  throw 'Office Deployment Tool signature is not valid Microsoft - stopping.'
}
Start-Process $odt -ArgumentList "/extract:`"$dir`"",'/quiet' -Wait
$setup = Join-Path $dir 'setup.exe'
if (-not (Test-Path $setup)) { throw 'Office Deployment Tool did not extract setup.exe.' }

$config = Join-Path $dir 'excel-only.xml'
@'
<Configuration>
  <Add OfficeClientEdition="64" Channel="Current">
    <Product ID="O365ProPlusRetail">
      <Language ID="ar-eg" />
      <Language ID="en-us" />
      <ExcludeApp ID="Access" />
      <ExcludeApp ID="Groove" />
      <ExcludeApp ID="Lync" />
      <ExcludeApp ID="OneDrive" />
      <ExcludeApp ID="OneNote" />
      <ExcludeApp ID="Outlook" />
      <ExcludeApp ID="PowerPoint" />
      <ExcludeApp ID="Publisher" />
      <ExcludeApp ID="Teams" />
      <ExcludeApp ID="Word" />
    </Product>
  </Add>
  <Updates Enabled="TRUE" Channel="Current" />
  <Display Level="Full" AcceptEULA="TRUE" />
  <Property Name="FORCEAPPSHUTDOWN" Value="FALSE" />
</Configuration>
'@ | Set-Content -Path $config -Encoding UTF8

Write-Host 'Installing the latest Excel only (Microsoft 365, Current Channel)...'
$p = Start-Process $setup -ArgumentList '/configure',"`"$config`"" -Wait -PassThru
if ($p.ExitCode -ne 0) { throw "Excel setup finished with code $($p.ExitCode)." }
Write-Host 'Latest Excel installed. Open Excel once and sign in with the licensed Microsoft account to activate.'
