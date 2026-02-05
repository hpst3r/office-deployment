# install Office 2024 LTSC over any existing Office installation.

[string]$OdtUri = 'https://files.example.com/office/odt/odt.exe'

[string]$LicenseKey = "foobar"
[string]$Company = "barbaz"

[Path]$WorkingDir = ( Join-Path $env:TEMP (Get-Date -UFormat %s) )

# note that this example excludes the Outlook for Windows thick client
$ConfigXml = @"
<Configuration ID="4646d0a1-9ce3-483d-b5f5-80f6d94052ac" MigrateArch="TRUE">
  <Add OfficeClientEdition="64" Channel="PerpetualVL2024">
    <Product ID="Standard2024Volume" PIDKEY="{0}">
      <Language ID="en-us" />
      <Language ID="MatchOS" />
      <ExcludeApp ID="Outlook" />
    </Product>
  </Add>
  <Property Name="SharedComputerLicensing" Value="0" />
  <Property Name="FORCEAPPSHUTDOWN" Value="TRUE" />
  <Property Name="DeviceBasedLicensing" Value="1" />
  <Property Name="SCLCacheOverride" Value="0" />
  <Property Name="AUTOACTIVATE" Value="1" />
  <Updates Enabled="TRUE" />
  <RemoveMSI/>
  <AppSettings>
    <Setup Name="Company" Value="{1}" />
  </AppSettings>
  <Display Level="None" AcceptEULA="TRUE" />
</Configuration>
"@ -f $LicenseKey, $Company

if (Test-Path $WorkingDir) {
    Remove-Item -Path $WorkingDir -Recurse -Force
}

New-Item -ItemType Directory -Path $WorkingDir | Out-Null

$ConfigXml | Out-File -FilePath "$WorkingDir\config.xml"

$Odt = (Join-Path $WorkingDir 'odt.exe')

Invoke-WebRequest $OdtUri -OutFile $Odt

Start-Process -FilePath $Odt -ArgumentList "/configure $("$WorkingDir\config.xml")" -Wait -NoNewWindow

if (Test-Path $WorkingDir) {
    Remove-Item -Path $WorkingDir -Recurse -Force
}
