$ErrorActionPreference = 'Stop'
Get-CimInstance Win32_ComputerSystem | Select-Object Manufacturer, Model, HypervisorPresent, @{Name='RAM_GB';Expression={[math]::Round($_.TotalPhysicalMemory/1GB,1)}}
Get-CimInstance Win32_Processor | Select-Object Name, NumberOfCores, NumberOfLogicalProcessors, VirtualizationFirmwareEnabled, SecondLevelAddressTranslationExtensions
Get-Volume | Where-Object DriveLetter | Select-Object DriveLetter, FileSystem, @{Name='FreeGB';Expression={[math]::Round($_.SizeRemaining/1GB,1)}}
Get-ComputerInfo | Select-Object WindowsProductName, WindowsVersion, OsBuildNumber
if (Get-Command Get-VM -ErrorAction SilentlyContinue) {
    Get-VM | Select-Object Name, State, ProcessorCount, MemoryAssigned
    Get-VMSwitch | Select-Object Name, SwitchType
}
