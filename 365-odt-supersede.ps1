$OdtUri = 'https://files.example.com/office/odt/odt.exe'

# pull a file from remote
$ConfigUri = 'https://files.example.com/office/odt/365-odt-supersede.xml'

# OR
$TenantId = ""
$ConfigXml = @"
<Configuration ID="3c3a38a2-b1ab-4cc0-aae8-17eeb7505743">
    <Info Description="In-place upgrade to Office 365"/>
    <Add OfficeClientEdition="64" Channel="Current" MigrateArch="TRUE">
        <Product ID="O365BusinessRetail">
            <Language ID="en-us"/>
            <Language ID="MatchOS"/>
            <ExcludeApp ID="Groove"/>
            <ExcludeApp ID="Lync"/>
        </Product>
    </Add>
    <Property Name="SharedComputerLicensing" Value="0" />
    <Property Name="FORCEAPPSHUTDOWN" Value="TRUE" />
    <Property Name="DeviceBasedLicensing" Value="0" />
    <Property Name="SCLCacheOverride" Value="0" />
    <Property Name="TenantId" Value="{0}" />
    <Updates Enabled="TRUE" />
    <RemoveMSI/>
    <AppSettings>
        <User Key="software\microsoft\office\16.0\excel\options" Name="defaultformat" Value="51" Type="REG_DWORD" App="excel16" Id="L_SaveExcelfilesas"/>
        <User Key="software\microsoft\office\16.0\powerpoint\options" Name="defaultformat" Value="27" Type="REG_DWORD" App="ppt16" Id="L_SavePowerPointfilesas"/>
        <User Key="software\microsoft\office\16.0\word\options" Name="defaultformat" Value="" Type="REG_SZ" App="word16" Id="L_SaveWordfilesas"/>
    </AppSettings>
    <Display Level="None" AcceptEULA="TRUE"/>
</Configuration>
"@ -f $TenantId

$WorkingDir = ( Join-Path $env:TEMP (Get-Date -UFormat %s) )

if (Test-Path $WorkingDir) {
    Remove-Item -Path $WorkingDir -Recurse -Force
}

New-Item -ItemType Directory -Path $WorkingDir | Out-Null

$Odt = (Join-Path $WorkingDir 'odt.exe')

$ConfigPath = (Join-Path $WorkingDir 'config.xml')

# download from remote
Invoke-WebRequest $ConfigUri -OutFile $ConfigPath

# inline
$ConfigXml | Out-File -FilePath $ConfigPath

Invoke-WebRequest $OdtUri -OutFile $Odt

Start-Process -FilePath $Odt -ArgumentList "/configure $($ConfigPath)" -Wait -NoNewWindow
