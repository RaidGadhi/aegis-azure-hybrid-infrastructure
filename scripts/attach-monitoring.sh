#!/usr/bin/env bash
set -euo pipefail
root=$(cd "$(dirname "$0")/../terraform" && pwd)
rg=$(terraform -chdir="$root" output -raw resource_group)
loc=$(terraform -chdir="$root" output -raw location)
dcr=$(terraform -chdir="$root" output -raw dcr_id)
if [[ $# == 0 ]]; then set -- aegis-node1; fi
for node in "$@"; do
  [[ $node == aegis-node1 || $node == aegis-node2 ]] || exit 2
  id=$(az connectedmachine show -g "$rg" -n "$node" --query id -o tsv)
  az connectedmachine extension create --name AzureMonitorLinuxAgent --publisher Microsoft.Azure.Monitor --type AzureMonitorLinuxAgent --machine-name "$node" --resource-group "$rg" --location "$loc" --enable-auto-upgrade true
  az monitor data-collection rule association create --name aegis-linux --resource "$id" --rule-id "$dcr"
done
