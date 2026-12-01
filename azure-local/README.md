# Azure Local evaluation (separate, unvalidated)

Do not label the Arc Linux pair as Azure Local. This track is blocked until the host, subscription, licensing and deployment region are checked. Microsoft documents a virtual Azure Local evaluation on Windows 11 or Windows Server 2022 or later with Hyper-V; virtual deployments are educational/demo only and not Microsoft Support-supported production deployments.

## Gate

Microsoft's virtual deployment guide (checked 2026-12-01) specifies physical host RAM >=48 GB for one node or >=72 GB for two, 1 TB SSD, nested virtualization capable Intel VT-x/AMD-V, and per-node 32 GB RAM, four vCPUs, secure boot/TPM, two or more network adapters, 127 GB boot disk and two dynamic data disks. Consult the current version-specific guide before provisioning. A single node cannot demonstrate inter-node failover. For physical production, choose an Azure Local catalog solution and check current CPU/ECC/storage/network/firmware requirements; do not treat nested lab results as production support evidence.

## Deployment plan

1. Run `../powershell/Inspect-Host.ps1`; confirm free storage, Hyper-V availability, firmware virtualization, resources and license/trial terms. Confirm subscription and supported region, required role assignments, outbound Azure endpoints, local DNS/time, IP allocation and AD or local identity prerequisites for the selected release.
2. Follow the official [virtual deployment guide](https://learn.microsoft.com/en-us/azure/azure-local/deploy/deployment-virtual) for a dedicated Hyper-V switch, NAT or external uplink, Gen 2 VMs, fixed memory, Secure Boot/TPM, nested virtualization, MAC spoofing and dedicated virtual data disks. Do not enable nesting or alter physical network adapters on a production machine.
3. Obtain the Azure Local OS ISO from the official portal, install it, configure unique node names and management IPs, and complete the Azure Local-specific [Arc registration and permissions](https://learn.microsoft.com/en-us/azure/azure-local/deploy/deployment-arc-register-server-permissions). Generic `azcmagent connect` alone does not deploy Azure Local.
4. Use the official [Azure portal deployment workflow](https://learn.microsoft.com/en-us/azure/azure-local/deploy/deploy-via-portal). Select the applicable release and network intents, identity method, witness and storage configuration. Resolve validation errors before deployment. Let the solution deployment configure clustering and storage; do not manually build a second Windows cluster on the Azure Local nodes.
5. Verify Azure Local resource deployment state, cluster node membership, quorum/witness, CSVs and Storage Spaces Direct pool/disk health with `../powershell/Get-ClusterEvidence.ps1`. Run the release-appropriate cluster validation workflow; do not run storage-disruptive Test-Cluster tests on a live workload.
6. Deploy two small Linux VMs using the supported Azure Local VM management workflow. Place on separate nodes where supported; apply AEGIS Ansible configuration and run S01/S02. Use planned drain/migration and a controlled node shutdown only after verifying quorum and storage resiliency. Observe VM migration/restart versus service VIP failover; record cluster storage health and repair duration separately.
7. Capture actual deployment, topology, tests and cleanup evidence. Verify service and guest licensing charges, trial expiration and cleanup. Do not claim an actual Azure Local deployment until these steps succeed.

## Target topology

```mermaid
flowchart TB
  Azure[Azure Local resource / management] -. outbound .-> Cluster
  subgraph Cluster[Two-node Azure Local evaluation]
    N1[Hyper-V node 1] <--> N2[Hyper-V node 2]
    N1 --> S2D[Storage Spaces Direct / CSV]
    N2 --> S2D
    N1 --> VM1[AEGIS VM 1]
    N2 --> VM2[AEGIS VM 2]
  end
  Witness[Supported quorum witness] -. quorum .-> Cluster
  Local[Local client] --> VIP[Workload VIP]
  VIP --> VM1
  VIP --> VM2
```

S2D pools eligible disks across nodes; it is not equivalent to an external Fibre Channel SAN. Quorum determines cluster membership and prevents certain split-brain situations; witness does not store application data. Storage resiliency and capacity need separate validation. A nested host remains a common physical failure domain.

Azure Local disconnected operations is a distinct offering with a local control plane and specific eligibility/hardware requirements. AEGIS's WAN-loss drill only evaluates a connected environment temporarily losing egress. See [official overview](https://learn.microsoft.com/en-us/azure/azure-local/manage/disconnected-operations-overview).
