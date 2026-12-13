#!/usr/bin/env bash
set -euo pipefail

python3 -m http.server 8088 --bind 127.0.0.1 >/dev/null 2>&1 &
PID=$!
sleep 1

ps -o pid,ppid,ni,stat,cmd -p "$PID"
ss -tulpn | grep ":8088" || true

sudo renice +5 -p "$PID"
ps -o pid,ni,stat,cmd -p "$PID"

kill -15 "$PID"
sleep 1
ps -p "$PID" || echo "Process $PID terminated cleanly"
