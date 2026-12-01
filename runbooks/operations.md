# Operational troubleshooting

| Symptom | Check | Recovery |
|---|---|---|
| VIP failure | `ip -br addr`, `journalctl -u keepalived`, `systemctl status haproxy`, client ARP, L2 firewall | Restore proxy or peer connectivity; ensure one VIP owner |
| HTTP 503 | `curl http://127.0.0.1:8080/health`, `journalctl -u nginx -u haproxy`, `haproxy -c -f /etc/haproxy/haproxy.cfg` | Repair service/config, `systemctl start nginx`, validate both backends |
| Node down | Hypervisor console, host resource/storage/network state | Restore node, verify VIP ownership and backend health; rebuild if unrecoverable |
| Arc disconnected | `sudo azcmagent show`, `sudo azcmagent check --location <region>`, `journalctl -u himdsd` where present, `/var/opt/azcmagent/log/` | Restore DNS/time/outbound HTTPS and proxy config, allow heartbeat; use official recovery guide for expired identity |
| No Azure logs | Extension status, DCR association, workspace query, quota, `/var/log/azure/Microsoft.Azure.Monitor.AzureMonitorLinuxAgent/`, `/etc/opt/microsoft/azuremonitoragent/config-cache/` | Repair association/extension/network; query actual timestamps and ingestion lag |
| Local telemetry missing | `systemctl status aegis-health.timer`, `journalctl -u aegis-health.service`, `journalctl -t aegis-health` | Start timer, check curl/rsyslog, restore from Ansible |
| Data loss | Direct node `/record.json`, compare checksums | Follow backup drill; restore verified off-node copy, verify served hash |

On WAN recovery remove only `inet aegis_isolation` if it still exists: `sudo nft delete table inet aegis_isolation`. Do not flush firewall rules. Check outbound connectivity, Arc status, heartbeat and syslog ingestion. Record both local uptime and management recovery separately. Some telemetry can be delayed or lost; no guarantee of complete replay. Do not re-register a machine simply because a short outage occurred.
