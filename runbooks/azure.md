# Azure foundation, Arc and Monitor

From the Linux/WSL controller, after accepting the [cost gate](../docs/prerequisites.md):

```bash
az login
az account set --subscription '<personal-subscription-id>'
export ARM_SUBSCRIPTION_ID=$(az account show --query id -o tsv)
bash scripts/azure-preflight.sh
cp terraform/terraform.tfvars.example terraform/terraform.tfvars
# Edit prefix, region, leave optional alert/RBAC blank initially.
terraform -chdir=terraform init
terraform -chdir=terraform validate
terraform -chdir=terraform plan -out=lab.tfplan
terraform -chdir=terraform apply lab.tfplan
terraform -chdir=terraform output
```

Check plan for unexpected resources. AzureRM v4 requires subscription ID (the environment variable above). Local state is intentionally used for a single operator; never commit it. Retain state securely until cleanup. A team would use an encrypted remote backend with locking and constrained access.

## Register each node

Get subscription and tenant IDs using `az account show --query '{subscription:id,tenant:tenantId}' -o json`. Copy `scripts/arc-onboard-linux.sh` to each VM over SSH. Run on node1 then node2 with actual values from Terraform and your account:

```bash
sudo bash arc-onboard-linux.sh '<subscription>' '<tenant>' '<rg>' '<region>'
```

If device-code sign-in is disallowed by Conditional Access, use the official Azure portal-generated onboarding script or an approved short-lived identity; do not bypass policy. Verify `sudo azcmagent show` and `sudo azcmagent check --location <region>`. From controller:

```bash
RG=$(terraform -chdir=terraform output -raw resource_group)
az connectedmachine list -g "$RG" -o table
bash scripts/attach-monitoring.sh aegis-node1 aegis-node2
az connectedmachine extension list -g "$RG" --machine-name aegis-node1 -o table
az connectedmachine extension list -g "$RG" --machine-name aegis-node2 -o table
```

The extension uses the Arc machine's system-assigned managed identity. The DCR selects telemetry; installation alone does not guarantee data. Confirm in Azure portal: Azure Arc > Machines > Extensions; Monitor > Data Collection Rules > Resources; Log Analytics workspace > Logs. After ingestion, run `Heartbeat | take 10`, `Syslog | take 10`, `Perf | take 10` and saved queries. Verify both node names match expected inventory. `logger -p local0.warning -t aegis-health 'backend=down proxy=up test=true'` generates a deliberately labeled test event. Do not treat it as a real failure. For optional Windows Server, run `powershell/Onboard-Windows.ps1` with IDs in elevated PowerShell; Windows monitoring is not included in the Linux DCR. Create a separate Windows DCR from the portal for Windows event/performance streams and use the Windows AMA extension if required.

## Governance / alerting

`bash governance/check-tags.sh "$RG"` lists Arc identity, connection and policy state. Test audit with a temporary wrong Project tag via `az tag update --resource-id "$ID" --operation Merge --tags Project=drift-test`; `$ID` must be the lab Arc resource ID. Trigger `az policy state trigger-scan -g "$RG"`, allow asynchronous evaluation, then restore `Project=AEGIS`. Policy audit is not in-guest drift or remediation. For guest configuration, check current Machine Configuration pricing and supported OS/extension requirements before enabling; deliberately excluded from default deployment.

After both node heartbeats exist, set `alert_email` in tfvars, review/apply plan. The query uses a fixed expected list and detects absence even when no recent row exists. A 5-minute evaluation/15-minute window with a 10-minute freshness threshold means detection is not instantaneous. Monitor > Alerts > Alert rules / Action groups. Test with the WAN drill and record actual alert time. Keep email private. Disable with empty `alert_email` and apply.
