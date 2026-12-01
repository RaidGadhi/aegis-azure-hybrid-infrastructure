param([Parameter(Mandatory)][string]$SubscriptionId,[Parameter(Mandatory)][string]$TenantId,[Parameter(Mandatory)][string]$ResourceGroup,[Parameter(Mandatory)][string]$Location)
$ErrorActionPreference = 'Stop'
# Run from elevated PowerShell on a dedicated Windows Server evaluation VM.
$agent = "$env:ProgramFiles\AzureConnectedMachineAgent\azcmagent.exe"
if (!(Test-Path $agent)) {
    $msi = Join-Path $env:TEMP 'AzureConnectedMachineAgent.msi'
    Invoke-WebRequest -Uri 'https://aka.ms/AzureConnectedMachineAgent' -OutFile $msi
    $sig = Get-AuthenticodeSignature $msi
    if ($sig.Status -ne 'Valid' -or $sig.SignerCertificate.Subject -notmatch 'Microsoft') { throw 'Untrusted MSI' }
    $p = Start-Process msiexec.exe -ArgumentList "/i `"$msi`" /qn /norestart" -Wait -PassThru
    if ($p.ExitCode -notin 0,3010) { throw "MSI failed: $($p.ExitCode)" }
    Remove-Item $msi
}
& $agent check --location $Location
if ($LASTEXITCODE) { throw 'Connectivity check failed' }
& $agent connect --subscription-id $SubscriptionId --tenant-id $TenantId --resource-group $ResourceGroup --location $Location --tags 'Project=AEGIS,Environment=lab,DataClass=synthetic' --use-device-code
if ($LASTEXITCODE) { throw 'Arc registration failed' }
& $agent show
