#!/usr/bin/env bash
set -eu
backend=down; proxy=down
curl -fsS --max-time 2 http://127.0.0.1:8080/health >/dev/null && backend=up
curl -fsS --max-time 2 http://127.0.0.1/health >/dev/null && proxy=up
level=info
[[ $backend == up && $proxy == up ]] || level=warning
logger -p "local0.$level" -t aegis-health "backend=$backend proxy=$proxy"
