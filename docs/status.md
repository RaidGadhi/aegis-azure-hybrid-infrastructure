# Implementation status

| Component | Status |
|---|---|
| Repository source and runbooks | Implemented |
| Python availability probe and summarizer | Locally tested; see evidence/build-validation.md |
| Terraform Azure foundation / optional alerts / tag policy | Implemented, Azure deployment pending |
| Ansible service pair / systemd health | Implemented, two-VM deployment pending |
| Arc Linux onboarding and AMA / DCR | Implemented, real subscription validation pending |
| Windows Arc onboarding | Optional script, not executed |
| KQL / Workbook | Authored, live telemetry validation pending |
| WAN isolation and backup/restore | Implemented, lab execution pending |
| S01–S07 | Pending |
| Azure Local | Blocked by unknown host/subscription; separate design only |

Use this document as a living record. Change status only after recording evidence. CI checks syntax/configuration and utilities; a green CI run is not cloud deployment or VM resilience evidence.
