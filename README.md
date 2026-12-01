# AEGIS — Azure hybrid infrastructure

AEGIS is a hybrid infrastructure lab for evaluating local service availability during loss of Azure management connectivity. Two Linux VMs provide a redundant HTTP endpoint; Azure Arc provides inventory, Azure Monitor collects operating-system and service telemetry, and Azure Policy audits resource tags. The workload and all addresses are synthetic.

**Status:** implementation files and local probe tests are included. Azure provisioning, Arc registration, VM failover and Azure Local deployment require a real lab and have not been validated by this repository's initial build. See [implementation status](docs/status.md).

## Architecture

```mermaid
flowchart TB
    client[Local client / independent probe] --> vip[Local virtual IP :80]
    subgraph site[Local lab network]
      vip --> p1[Node 1: HAProxy / Keepalived]
      vip --> p2[Node 2: HAProxy / Keepalived]
      p1 <-->|VRRP unicast| p2
      p1 --> n1[Node 1: nginx :8080]
      p1 --> n2[Node 2: nginx :8080]
      p2 --> n1
      p2 --> n2
      n1 --> d1[Local synthetic record]
      n2 --> d2[Local synthetic record]
    end
    subgraph azure[Azure management plane]
      arc[Arc server resources / identities]
      dcr[Data collection rule]
      law[Log Analytics workspace]
      policy[Tag audit / RBAC]
      workbook[Workbook / optional heartbeat alert]
      dcr --> law --> workbook
      policy --> arc
    end
    p1 -. outbound TLS / Arc + AMA .-> arc
    p2 -. outbound TLS / Arc + AMA .-> arc
    p1 -. telemetry .-> law
    p2 -. telemetry .-> law
    arc -. configuration .-> dcr
```

The VIP is owned by one node at a time, and either proxy can route to both healthy backends. Loss of cloud connectivity removes cloud management visibility but does not remove the local traffic path. Both nodes may share a physical hypervisor in this lab; this is not physical-host HA. The replicated static record is not a distributed database.

## Deploy

1. Read [cost and prerequisites](docs/prerequisites.md) and [deployment runbook](runbooks/deploy.md).
2. Create two Ubuntu VMs on the same isolated L2 segment. Configure static addresses, SSH keys and a free VIP.
3. Copy `ansible/inventory.example.yml` to `ansible/inventory.yml` and edit the addresses/interface/user. Run `ansible-playbook -i ansible/inventory.yml ansible/site.yml` from a Linux controller or WSL2.
4. Verify `curl http://<VIP>/health` from a client on the lab network. Use [resilience tests](resilience-tests/README.md) to establish a baseline.
5. Use Azure CLI and Terraform to create the management resources; register the two machines with Arc, install the Azure Monitor Agent and associate the DCR. Follow [Arc and monitoring](runbooks/azure.md).
6. Import the [workbook](monitoring/workbooks/README.md) and run the KQL queries. Enable the optional paid alert only after confirming telemetry and pricing.
7. Run the failure drills, retain sanitized evidence and update the implementation status.

## Repository guide

| Path | Purpose |
|---|---|
| `terraform/` | Azure resource group, workspace, DCR, optional alert and RBAC, tag audit policy |
| `ansible/` | Repeatable Linux service pair configuration |
| `scripts/` | Arc onboarding, monitoring attachment, health telemetry, backup/restore |
| `resilience-tests/` | External availability sampler, summary, safe egress isolation, failure matrix |
| `monitoring/` | KQL and workbook source |
| `azure-local/` | Separate Microsoft Azure Local evaluation path |
| `runbooks/` | Deployment, operational diagnostics, and cleanup |
| `architecture/` | Failure domains and decisions |
| `evidence/` | Reproducible test evidence guidance and initial local test report |

## Scope and limitations

- Lab HTTP only; no sensitive data, public listener, production TLS, or production authentication design.
- VRRP is not a consensus protocol. An L2 partition can create duplicate VIP ownership. No fencing, shared storage or database replication is implemented.
- Azure Arc-enabled servers are not Azure Local. A separate [Azure Local track](azure-local/README.md) covers nested evaluation and cluster evidence.
- A temporary WAN outage is not Azure Local disconnected operations.
- The Azure workspace quota and budget alerts do not guarantee zero charges. Check current subscription pricing and [remove resources](runbooks/cleanup.md) after testing.

See [architecture assessment](architecture/assessment.md), [demo procedure](docs/demo.md) and [references](docs/references.md).
