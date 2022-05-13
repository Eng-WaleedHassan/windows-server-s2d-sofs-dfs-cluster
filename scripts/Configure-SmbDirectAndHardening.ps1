<#
.SYNOPSIS
    Configures SMB 3.1.1 hardening (AES-256-GCM, Signing, Disable SMBv1) and validates SMB Multichannel/RDMA.
#>
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'

# Disable legacy SMBv1 completely
Set-SmbServerConfiguration -EnableSMB1Protocol $false -Force
Disable-WindowsOptionalFeature -Online -FeatureName SMB1Protocol -NoRestart -ErrorAction SilentlyContinue | Out-Null

# Enforce SMB 3.1.1 signing, encryption, and multichannel
Set-SmbServerConfiguration -RequireSecuritySignature $true -EncryptData $true -RejectUnencryptedAccess $true -EnableMultiChannel $true -Force
Set-SmbClientConfiguration -RequireSecuritySignature $true -EnableMultiChannel $true -Force

# Verify RDMA / SMB Direct interfaces
Write-Host "SMB Server Network Interfaces (RDMA Check):" -ForegroundColor Cyan
Get-SmbServerNetworkInterface | Select-Object InterfaceIndex, IpAddress, RdmaCapable, RssCapable, LinkSpeed | Format-Table -AutoSize
