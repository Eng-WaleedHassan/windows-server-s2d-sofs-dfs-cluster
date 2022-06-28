# Windows Server Storage Spaces Direct (S2D), SOFS & DFS-R/DFS-N

Enterprise Microsoft storage and distributed file services blueprint covering a **4-Node Windows Server 2022 Datacenter Storage Spaces Direct (S2D)** cluster with **SMB Direct (RDMA)**, **Scale-Out File Server (SOFS)** hardened with SMB 3.1.1 AES-256-GCM encryption, **Azure Cloud Witness**, and **DFS Namespaces + DFS Replication** backlog automation.

## Architecture Overview

![Windows Server S2D & DFS Architecture](docs/images/architecture.png)

## Deployment Workflow

![Windows Server S2D Deployment Flow](docs/images/deployment-flow.png)

## Repository Contents

| Path | Description |
|---|---|
| `scripts/Deploy-S2DClusterAndSOFS.ps1` | Validates 4-node hardware, creates Failover Cluster + Azure Cloud Witness, enables S2D, provisions Mirror-Accelerated Parity CSVs, and creates a Continuously Available SOFS share. |
| `scripts/Configure-SmbDirectAndHardening.ps1` | Configures Switch Embedded Teaming (SET), DCB/PFC QoS for SMB Direct RDMA, disables SMBv1, and enforces SMB 3.1.1 signing & AES-256-GCM encryption. |
| `scripts/Monitor-DFSRBacklogAndHealth.ps1` | Monitors DFS-R replication backlogs across all sending/receiving members, verifies staging quota sizing (top-32 files rule), and flags Event ID 4012/2213 errors. |
| `scripts/Audit-S2DClusterHealth.ps1` | Production daily health check for S2D physical disks, storage jobs, CSV status, cluster networks, and RDMA counters. |
| `runbooks/s2d-node-maintenance-and-dfsr-recovery.md` | Safe node drain/resume runbook for patching S2D nodes without storage degradation, plus DFS-R dirty-shutdown recovery. |


## Practical Notes

- Never drain a second S2D node until `Get-StorageJob` returns zero active repair jobs; on DFS-R, size the staging folder to at least the combined size of the 32 largest files in the replicated folder to prevent continuous staging thrash.

## Real-World Enterprise Context (Saudi Arabia & Egypt)

4-node hyperconverged Windows Server 2022 Storage Spaces Direct (S2D) cluster with Scale-Out File Server (SOFS) for FSLogix profiles and shared enterprise files across Riyadh HQ and Cairo branches, using Azure Cloud Witness for quorum.

## Prerequisites & Target Environment

| Requirement | Specification |
|---|---|
| **OS & Hardware** | 4x Windows Server 2022 Datacenter nodes with RDMA 25GbE NICs & NVMe/SSD drives |
| **Cloud Quorum** | Azure Storage Account (Standard LRS) in UAE North / Qatar Central for Cloud Witness |
| **Networking** | Dedicated non-routable SMB/RDMA VLANs with PFC/ETS DCB enabled on TOR switches |
| **Ports** | TCP 445 (SMB 3.1.1), TCP 3343 (Cluster), TCP 443 (Azure Cloud Witness) |

## Quick-Start Implementation Steps

1. **Clone & Review Parameters:**
   ```bash
   git clone https://github.com/Eng-WaleedHassan/windows-server-s2d-sofs-dfs-cluster.git
   cd windows-server-s2d-sofs-dfs-cluster
   ```
2. **Run PowerShell Automation & Compliance Audits:**
   ```powershell
   .\scripts\Audit-S2DClusterHealth.ps1
   .\scripts\Configure-SmbDirectAndHardening.ps1
   .\scripts\Deploy-S2DClusterAndSOFS.ps1
   ```

## Post-Deployment Verification Commands

```bash
Get-StoragePool S2D* | Get-PhysicalDisk | Select FriendlyName, HealthStatus, OperationalStatus
Get-SmbMultichannelConnection | Format-Table ServerName, ClientIpAddress, ServerIpAddress, MaxChannels
dfsrdiag backlog /rgname:<RG> /rfname:<RF> /smem:<Primary> /rmem:<Secondary>
```

## KSA & Egypt Multi-Site Topology & IP Plan

![windows-server-s2d-sofs-dfs-cluster Topology](docs/images/topology-and-matrix.png)

## Enterprise IP Addressing & VLAN Allocation Plan (KSA & Egypt)

| Site / Segment | Subnet / CIDR | VLAN | Purpose & Security Zone |
|---|---|---|---|
| **Riyadh HQ — Core Servers & AD** | `10.10.10.0/24` | VLAN 10 | Domain Controllers, AD CS PKI, DNS/DHCP, Management |
| **Riyadh HQ — ERP & App Tier** | `10.10.20.0/24` | VLAN 20 | SQL Always On, VMware vCenter, ERP/SharePoint/RDS |
| **Riyadh HQ — Backup & Storage** | `10.10.30.0/24` | VLAN 30 | Veeam v12 Hardened Linux Immutable Repo, iSCSI/vSAN |
| **Cairo Operations / DR Site** | `10.20.10.0/24` | VLAN 10 | Cairo Local DC, Branch File Sync, Secondary Firewall |
| **Regional Branches (Jeddah/Dammam/Alex)** | `10.30.0.0/16` | VLAN 40 | Branch Users, POS/Kiosk, Branch Switching & Wi-Fi |
| **Azure UAE North Hub & Spokes** | `10.100.0.0/16` | Cloud VNet | GatewaySubnet, Azure Firewall, Private Endpoints, AVD |
| **Isolated OT / Medical IoT / Quarantine** | `10.90.0.0/24` | VLAN 90/999 | Zero-Trust Isolated Zone (No Direct Internet Egress) |


## Notion Workspace Integration

Import the bundled `notion/` folder (`notion/Notion-Project-Hub.md` + `notion/implementation-tasks.csv`) directly into **Notion** (*Settings → Import → Markdown & CSV*) for an interactive project hub and task board.

## Author, Services & Direct Contact

**Waleed Abdel Wanis Hassan Hassanin** — *Senior IT Infrastructure & Systems Engineer | Founder of ServaSpace*  
12+ years of hands-on enterprise experience across **Saudi Arabia (Riyadh — Council of Cooperative Societies, 2015–2024; Al Sabiqat Technical Consultant, 2024–Present)** and **Egypt (Cairo — Independent Senior Consultant & Founder of ServaSpace)**.

- **Personal CV & Portfolio Website:** [https://waleedhassan.servaspace.com](https://waleedhassan.servaspace.com) *(Official ATS Executive CV & PDF)*
- **Enterprise IT & Cloud Services:** [https://servaspace.com](https://servaspace.com)
- **WhatsApp (Primary):** [+20 103 7777 823](https://wa.me/201037777823)
- **WhatsApp (Secondary):** [+20 155 44 82 882](https://wa.me/201554482882)
- **LinkedIn:** [https://www.linkedin.com/in/Eng-WaleedHassan](https://www.linkedin.com/in/Eng-WaleedHassan)
- **GitHub:** [https://github.com/Eng-WaleedHassan](https://github.com/Eng-WaleedHassan)
- **Email:** [eng.waleedhassan12@gmail.com](mailto:eng.waleedhassan12@gmail.com)
- **Certifications:** Fortinet NSE 4 FortiOS (2026) | Microsoft SC-300, AZ-104, MD-102 (2026) | Cisco CCNP Enterprise | MCSE (Cloud, Productivity, SharePoint, Server) | MCSA | Veeam & VMware Enterprise Specialist
