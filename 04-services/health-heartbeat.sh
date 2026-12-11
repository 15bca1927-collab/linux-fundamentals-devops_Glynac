#!/usr/bin/env bash
set -euo pipefail

while true; do
  echo "heartbeat ok from $(hostname) at$(date -u '+%Y-%m-%dT%H:%M:%SZ')"
  sleep 10
done
