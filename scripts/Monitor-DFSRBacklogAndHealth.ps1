<#
.SYNOPSIS
    Monitors DFS Replication backlogs across all replication groups and alerts on threshold breach.
#>
[CmdletBinding()]
param(
    [int]$BacklogWarningThreshold = 500,
    [string]$ReportCsv = ".\dfsr-backlog-$(Get-Date -Format 'yyyyMMdd-HHmm').csv"
)

$ErrorActionPreference = 'Stop'
$results = @()
$groups = Get-DfsReplicationGroup

foreach ($g in $groups) {
    $folders = Get-DfsReplicatedFolder -GroupName $g.GroupName
    $conns   = Get-DfsrConnection -GroupName $g.GroupName | Where-Object { $_.Enabled -eq $true }

    foreach ($c in $conns) {
        foreach ($f in $folders) {
            try {
                $backlog = Get-DfsrBacklog -GroupName $g.GroupName -FolderName $f.FolderName `
                    -SourceComputerName $c.SourceComputerName -DestinationComputerName $c.DestinationComputerName -ErrorAction Stop
                $count = @($backlog).Count
                $status = if ($count -ge $BacklogWarningThreshold) { 'WARNING' } else { 'OK' }
            } catch {
                $count = -1
                $status = "ERROR: $($_.Exception.Message)"
            }
            $results += [PSCustomObject]@{
                Group       = $g.GroupName
                Folder      = $f.FolderName
                Source      = $c.SourceComputerName
                Destination = $c.DestinationComputerName
                Backlog     = $count
                Status      = $status
            }
        }
    }
}

$results | Export-Csv -Path $ReportCsv -NoTypeInformation -Encoding UTF8
$results | Format-Table -AutoSize
