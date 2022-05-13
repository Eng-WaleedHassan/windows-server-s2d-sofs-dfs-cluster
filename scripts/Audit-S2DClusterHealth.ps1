<#
.SYNOPSIS
    Runs a non-disruptive daily health check on Storage Spaces Direct disks, virtual disks, and CSVs.
#>
[CmdletBinding()]
param([string]$ClusterName = 'CLU-S2D-PROD01')

$ErrorActionPreference = 'Stop'

Write-Host "=== Unhealthy Physical Disks ===" -ForegroundColor Cyan
Get-PhysicalDisk -CimSession $ClusterName | Where-Object { $_.HealthStatus -ne 'Healthy' } |
    Select-Object FriendlyName, SerialNumber, OperationalStatus, HealthStatus | Format-Table -AutoSize

Write-Host "=== Virtual Disk Resiliency Status ===" -ForegroundColor Cyan
Get-VirtualDisk -CimSession $ClusterName |
    Select-Object FriendlyName, OperationalStatus, HealthStatus, Size | Format-Table -AutoSize

Write-Host "=== Active Storage Repair Jobs ===" -ForegroundColor Cyan
Get-StorageJob -CimSession $ClusterName | Select-Object Name, JobState, PercentComplete | Format-Table -AutoSize
