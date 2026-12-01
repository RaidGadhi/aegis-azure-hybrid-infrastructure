# Demonstration sequence (after deployment)

1. Show architecture and explicitly describe local vs cloud failure domains.
2. Show Azure Arc machines, system-assigned identities, DCR associations and live heartbeat/performance/service KQL.
3. Run probe from observer. Stop one nginx service and show traffic continuing through the remaining backend. Restore it; show HAProxy/health logs.
4. Shut down current VIP owner in a disposable environment, measure observed interruption and recover node.
5. Show reversible WAN isolation, local health continuing and eventual Arc/AMA state recovery. Distinguish Arc heartbeat from AMA heartbeat and report actual ingestion gaps.
6. Show backup checksum and restoration timing; explain RTO/RPO limits, then WAF trade-offs and Azure Local hardware gate.

## Interview checkpoints

- Why Arc rather than Azure VMs? Why does the data plane survive WAN loss?
- What is the difference between Arc inventory heartbeat and Log Analytics Heartbeat? How do you distinguish host failure from an egress failure?
- How does the DCR relate to the extension, identity and workspace? What if the DCR is missing?
- Why HAProxy health checks and VRRP? What happens on a network partition? Why isn't VRRP a substitute for cluster quorum or fencing?
- How would Azure Local's Hyper-V, CSVs, S2D and witness differ from a Fibre Channel SAN cluster?
- What does your observed probe interval prove and not prove? How would you measure a real RPO for changing data?
- Why audit-only policy and opt-in alerts? What would you change for production?

Avoid claiming live Azure or Azure Local results until you can demonstrate them. Record real observations rather than memorizing invented numbers.
