<#
.SYNOPSIS
    Deploys a 4-node Windows Server 2022 Storage Spaces Direct (S2D) cluster with Cloud Witness & SOFS.
#>
[CmdletBinding()]
param(
    [string[]]$Nodes = @('S2D-NODE01', 'S2D-NODE02', 'S2D-NODE03', 'S2D-NODE04'),
    [string]$ClusterName = 'CLU-S2D-PROD01',
    [string]$ClusterIp = '10.10.20.50',
    [string]$SofsRoleName = 'SOFS-CORP01',
    [Parameter(Mandatory)] [string]$CloudWitnessAccount,
    [Parameter(Mandatory)] [string]$CloudWitnessKey
)

$ErrorActionPreference = 'Stop'

Write-Host "[1/5] Running Cluster Validation (Storage Spaces Direct)..." -ForegroundColor Cyan
Test-Cluster -Node $Nodes -Include "Storage Spaces Direct","Inventory","Network","System Configuration"

Write-Host "[2/5] Creating Failover Cluster $ClusterName..." -ForegroundColor Cyan
New-Cluster -Name $ClusterName -Node $Nodes -StaticAddress $ClusterIp -NoStorage

Write-Host "[3/5] Configuring Azure Cloud Witness..." -ForegroundColor Cyan
Set-ClusterQuorum -Cluster $ClusterName -CloudWitness -AccountName $CloudWitnessAccount -AccessKey $CloudWitnessKey

Write-Host "[4/5] Enabling Storage Spaces Direct (S2D)..." -ForegroundColor Cyan
Enable-ClusterStorageSpacesDirect -CimSession $ClusterName -Confirm:$false -Verbose

Write-Host "[5/5] Provisioning 3-Way Mirror CSV & Scale-Out File Server..." -ForegroundColor Cyan
New-Volume -CimSession $ClusterName -FriendlyName 'CSV-Prod-Apps' `
    -FileSystem CSVFS_ReFS -StoragePoolFriendlyName 'S2D*' -Size 4TB -ResiliencySettingName Mirror

Add-ClusterScaleOutFileServerRole -Cluster $ClusterName -Name $SofsRoleName
New-Item -Path 'C:\ClusterStorage\CSV-Prod-Apps\CorpData' -ItemType Directory -Force | Out-Null
New-SmbShare -Name 'CorpData' -Path 'C:\ClusterStorage\CSV-Prod-Apps\CorpData' `
    -ScopeName $SofsRoleName -ContinuouslyAvailable $true -EncryptData $true -FullAccess 'CORP\Domain Admins'

Write-Host "S2D Cluster $ClusterName and SOFS share \\$SofsRoleName\CorpData deployed successfully." -ForegroundColor Green
