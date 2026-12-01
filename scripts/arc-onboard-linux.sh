#!/usr/bin/env bash
set -euo pipefail
[[ $# == 4 ]] || { echo "Usage: $0 SUBSCRIPTION TENANT RESOURCE_GROUP REGION" >&2; exit 2; }
[[ $EUID == 0 ]] || { echo 'Run with sudo on a personal lab VM' >&2; exit 2; }
[[ $(hostname -s) == aegis-node1 || $(hostname -s) == aegis-node2 ]] || { echo 'Unexpected hostname; set the lab hostname first' >&2; exit 2; }
if ! command -v azcmagent >/dev/null; then
  tmp=$(mktemp); trap 'rm -f "$tmp"' EXIT
  curl --fail --silent --show-error --location https://aka.ms/azcmagent -o "$tmp"
  bash "$tmp"
fi
azcmagent check --location "$4"
# Interactive Microsoft Entra authentication; never store credentials.
azcmagent connect --subscription-id "$1" --tenant-id "$2" --resource-group "$3" --location "$4" --resource-name "$(hostname -s)" --tags 'Project=AEGIS,Environment=lab,DataClass=synthetic' --use-device-code
azcmagent show
