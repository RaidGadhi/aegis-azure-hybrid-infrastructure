# Cleanup

Confirm current subscription and resource group. Save only sanitized evidence. For each registered lab machine, remove associated DCR and AMA extension from the controller before disconnecting, then run `sudo azcmagent disconnect` on each Linux VM (elevated equivalent on Windows), using authorized interactive sign-in if requested. Check the Azure Arc resource is removed. If agent is unreachable, follow official local/cloud removal instructions rather than reusing machine identity.

```bash
RG=$(terraform -chdir=terraform output -raw resource_group)
for NODE in aegis-node1 aegis-node2; do
  ID=$(az connectedmachine show -g "$RG" -n "$NODE" --query id -o tsv)
  az monitor data-collection rule association delete --name aegis-linux --resource "$ID" --yes
  az connectedmachine extension delete -g "$RG" --machine-name "$NODE" --name AzureMonitorLinuxAgent --yes
done
# After agents have disconnected and unmanaged Arc/workbook resources have been reviewed:
terraform -chdir=terraform plan -destroy
terraform -chdir=terraform destroy
az group exists -n "$RG"
```

These operations delete resources/data. Review any manually created workbook, budget, role, or unrelated resources before destruction; remove lab-only manual resources individually if Terraform refuses RG deletion. Remove the separate Azure Local deployment with its own official cleanup workflow. Review Cost Management for delayed usage. Power off/delete disposable VMs and their backups only after preserving required evidence. Retain state until destruction succeeds; never upload it publicly.
