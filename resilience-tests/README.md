# Failure drills

All drills are **pending** on the real lab. Use only disposable AEGIS nodes. Keep a hypervisor console available and restore baseline before each test. From a separate observer run:

```bash
python3 resilience-tests/probe.py http://192.168.56.50/health evidence/runs/S01.csv --duration 180
python3 resilience-tests/summarize.py evidence/runs/S01.csv
```

Run failure actions in a second terminal, record UTC start/end and logs. Keep sampling before and after the action. Targets: application/backend or node failover within 10 seconds, no sampled outage during WAN loss, record restore within 5 minutes and synthetic record RPO <= 5 minutes. These are lab objectives, not guarantees. Change sample duration as necessary; the 1-second default cannot prove zero downtime.

| ID | Failure injection | Verify and rollback |
|---|---|---|
| S01 | `sudo systemctl stop nginx` on node1 | Proxy routes to healthy backend; check local health logs; `sudo systemctl start nginx` |
| S02 | Shut down active VIP VM from hypervisor | VIP migrates, surviving backend serves; boot VM and verify membership; physical host failure untested |
| S03 | On both consoles, run `sudo bash isolate-egress.sh 192.168.56.0/24 1200` after copying script | Keep LAN access; confirm Azure endpoints inaccessible and local probe healthy; observe Azure Arc from external controller. Egress blocks all off-subnet IPv4 and non-loopback IPv6, not only Azure. No remote-subnet SSH. Auto rollback after 20 minutes; manual `sudo nft delete table inet aegis_isolation` |
| S04 | Append a harmless comment to `/etc/nginx/conf.d/aegis.conf` and change Arc Project tag as described in Azure runbook | Check Ansible `--check --diff` detects config drift (do after packages installed); apply to remediate. Policy evaluates tag drift separately, restore tag manually |
| S05 | Back up record to observer storage; rename node1 record, leaving node2 unchanged | Measure recovery and checksum using commands below; verify direct node1, not just VIP |
| S06 | Recreate one failed node with same address/name after removing stale Arc identity | Re-run Ansible, re-register Arc, attach AMA, compare service/config; record time to local service recovery and management separately |
| S07 | After S03, restore egress | Verify agent connectivity and extension health, first post-outage heartbeat and telemetry; compare event and ingestion timestamps; record missing intervals rather than assuming replay |

For S03/S07 use a probe duration spanning the entire outage plus recovery (e.g. 1800 seconds), and confirm management observer has its own internet path. Do not do both-node failure tests while the system has unresolved faults. For S05 stop writes (the lab record is static):

```bash
# On node1 (copy scripts first); back up to a NEW directory, then transfer off-node.
bash backup-record.sh "$HOME/aegis-backup-001"
# On observer, use scp -r to retain the backup. Verify SHA256SUMS there.
# On node1, once off-node backup verified:
sudo mv /srv/aegis/record.json /srv/aegis/record.json.lost
curl -i http://127.0.0.1:8080/record.json
# Copy the verified backup from the observer into a new directory, then:
sudo bash restore-record.sh "$HOME/aegis-restored-backup"
curl -fsS http://127.0.0.1:8080/record.json | sha256sum
```

Measure full elapsed time from loss to verified HTTP restoration, not only restore script runtime. RPO is the timestamp/sequence of the newest recoverable data relative to loss; a static unchanged record demonstrates integrity but cannot establish real write-loss behavior. To demonstrate nonzero RPO, create a second synthetic version after backup and record both timestamps, then restore the older version and identify the lost update. No live replication or consistency guarantee across nodes. Clean up test record files and reconcile both nodes afterward.

For each run copy [evidence template](../evidence/test-record.md), attach sanitized CSV, summary, UTC event markers and relevant logs. Record manual intervention, actual behavior, limits, and any deviations. A recovered sample is not a precise failover timestamp; compare bounds in the summary. An unsuccessful run is useful evidence, not a reason to hide results.
