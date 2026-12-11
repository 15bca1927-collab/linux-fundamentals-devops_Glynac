#!/usr/bin/env bash
set -euo pipefail

LOG_FILE="${1:-sample_app.log}"
REPORT_FILE="${2:-audit_report.txt}"

if [[ ! -f "$LOG_FILE" ]]; then
  echo "Error: Log file '$LOG_FILE' not found." >&2
  exit 1
fi

TOTAL_LINES=$(wc -l < "$LOG_FILE")
ERROR_COUNT=$(grep -c "ERROR" "$LOG_FILE" || true)
WARN_COUNT=$(grep -c "WARN" "$LOG_FILE" || true)
TOP_IPS=$(grep -oE 'ip=[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+' "$LOG_FILE" | cut -d= -f2 | sort | uniq -c | sort -nr)
DISK_ROOT=$(df -h / | awk 'NR==2 {print $5 " used (" $3 "/" $2 ")"}')
MEM_AVAIL=$(free -h | awk '/^Mem:/ {print $7 " available of " $2}')

{
  echo "=== Linux System & Log Audit ==="
  echo "Host: $(hostname)"
  echo "Date: $(date '+%Y-%m-%d %H:%M:%S %Z')"
  echo "Log File: $LOG_FILE"
  echo "Total Entries: $TOTAL_LINES | Errors: $ERROR_COUNT | Warnings: $WARN_COUNT"
  echo ""
  echo "--- Error Lines ---"
  grep "ERROR" "$LOG_FILE" || echo "None"
  echo ""
  echo "--- IP Hit Counts ---"
  echo "$TOP_IPS"
  echo ""
  echo "--- Resource Snapshot ---"
  echo "Root Filesystem: $DISK_ROOT"
  echo "Memory: $MEM_AVAIL"
} > "$REPORT_FILE"

echo "Audit complete. Report written to $REPORT_FILE"
