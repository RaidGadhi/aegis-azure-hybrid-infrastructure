# Architecture assessment

## Failure boundaries

| Domain | Design | Residual risk |
|---|---|---|
| Application | Two nginx instances with HTTP health checks | Health endpoint does not verify every business transaction; record copies are static |
| Endpoint | Two HAProxy instances, VRRP movable VIP | L2 split can produce duplicate VIP, no quorum/fencing; active/standby VIP |
| Compute | Two guests, potentially separate hosts | One physical host is a common failure domain unless actually separated |
| Storage | Local copies and off-node backup | No replicated writes, storage HA, or shared-disk fencing |
| Network | Local segment and outbound NAT | Switch, router and NIC failures not redundant; management subnet logically restricted |
| Cloud | Azure Arc, AMA, DCR, workspace | Cloud inventory and log ingestion can become stale; local requests do not depend on Azure |
| Observer | External HTTP probe, per-node syslog | Observer is a single vantage point; local logs share guest failure domain |

Identity path: human Entra identity uses Azure RBAC to manage the lab RG. Each Arc machine has its own system-assigned identity; the agent uses outbound TLS to Azure services. This is distinct from local SSH and service accounts. No inbound cloud connection is needed by the workload. No custom Azure identity permissions are granted to the synthetic application.

## Well-Architected review

| Pillar | Design choice | Trade-off / production improvement |
|---|---|---|
| Reliability | Independent local data plane, redundant proxy/backend, bounded drills | Separate physical hosts/switches, supported cluster and replicated data, multi-vantage monitors, application-aware health and DR drills |
| Security | Synthetic data, private lab subnet, SSH keys, Entra/RBAC and tag audit | Add TLS, network microsegmentation, hardened images, credential rotation and approved policy/guest compliance; audit is not enforcement |
| Cost optimization | No cloud compute, narrow DCR, quota, opt-in alert | Quota can hide outages; forecast actual ingestion and negotiate retention based on requirements |
| Operational excellence | Ansible/Terraform, KQL, runbooks, CI and evidence format | Local state and CLI-managed Arc associations require inventory reconciliation; add remote state, staged rollout, approvals and centralized backup |
| Performance efficiency | Lightweight workloads, direct LAN path and 1s health checks | Measure throughput, latency and failure under load; no performance SLA or capacity test yet |
