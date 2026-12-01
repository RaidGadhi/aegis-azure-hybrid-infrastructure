# Run on an already deployed Azure Local or Windows failover cluster; read-only.
$ErrorActionPreference = 'Stop'
Import-Module FailoverClusters
Get-ClusterNode | Select-Object Name, State
Get-ClusterQuorum
Get-ClusterSharedVolume | Select-Object Name, State, OwnerNode
Get-ClusterGroup | Select-Object Name, State, OwnerNode
Get-StoragePool | Where-Object IsPrimordial -eq $false | Select-Object FriendlyName, HealthStatus, OperationalStatus
Get-VirtualDisk | Select-Object FriendlyName, ResiliencySettingName, HealthStatus, OperationalStatus
Get-StorageJob
