#!/usr/bin/env bash
set -euo pipefail
[[ $# == 1 ]] || { echo "Usage: $0 RESOURCE_GROUP"; exit 2; }
az connectedmachine list -g "$1" --query '[].{name:name,project:tags.Project,status:status,identity:identity.principalId}' -o table
az policy state list -g "$1" --query '[].{resource:resourceId,compliance:complianceState,policy:policyAssignmentName}' -o table
