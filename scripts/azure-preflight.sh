#!/usr/bin/env bash
set -euo pipefail
az account show --query '{subscription:name, state:state, tenant:tenantId}' -o table
for provider in Microsoft.HybridCompute Microsoft.GuestConfiguration Microsoft.HybridConnectivity Microsoft.Insights Microsoft.OperationalInsights Microsoft.PolicyInsights; do
  az provider register --namespace "$provider" --wait
  az provider show --namespace "$provider" --query '[namespace,registrationState]' -o tsv
done
az extension add --name connectedmachine --upgrade
