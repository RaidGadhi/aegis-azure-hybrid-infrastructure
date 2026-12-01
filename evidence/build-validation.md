# Initial build validation

Executed in the build container on 2026-12-01, not on Azure or the target lab.

| Check | Result |
|---|---|
| Python unittest suite | 3 passed (actual loopback HTTP success, HTTP 503, recovery; CSV capture; outage summarization and censored interval; invalid interval) |
| Bash syntax | All shell scripts parsed with `bash -n` |
| YAML and workbook JSON syntax | Parsed successfully |
| Jinja template rendering | All 3 templates rendered for both inventory nodes with strict undefined handling |
| nginx backend configuration and endpoint smoke test | Both rendered configurations passed `nginx -t` and served actual HTTP health and record responses on isolated loopback ports |
| Terraform provider validation | Not run: Terraform unavailable in build container; configured in CI |
| Ansible native syntax / deployment | Not run: Ansible unavailable in build container; syntax configured in CI |
| HAProxy, Keepalived, systemd, nftables failure drills | Not run: no target VM pair |
| Azure Arc, AMA, workbook, Policy, Azure Local | Not run: no subscription or eligible hardware available |

The HTTP test validates backend behavior and the probe's detection logic, not redundant service failover. No production SLA, Azure monitoring results or HA downtime figures are claimed.
