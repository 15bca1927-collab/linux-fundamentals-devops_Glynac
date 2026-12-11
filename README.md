# Linux Fundamentals: Shell, Permissions, Processes & Services

Hands-on DevOps fundamentals project built and verified on Fedora Linux.

## Repository Structure

1. **`01-shell/` — Shell Scripting & Log Auditing**
   - `sys_audit.sh`: Bash script using `set -euo pipefail`, `grep`, `awk`, `sort`, `uniq`, `df`, and `free` to parse application logs, count error/warning events, rank IP hits, and capture disk/memory snapshots.
   - Verified normal execution (exit code `0`) and missing-file error handling (exit code `1`).

2. **`02-permissions/` — Users, Groups & Least-Privilege Access**
   - `setup_permissions.sh`: Creates a non-login system user (`appuser`) and group (`appgroup`), provisions `/opt/demo-app` with `SGID` (`2770`) for group inheritance, and restricts sensitive configs (`750` / `640`).
   - Verified `appuser` can read `health.txt` while writes to `/opt/demo-app/config` are blocked with `Permission denied`.

3. **`03-processes/` — Process Inspection & Priority Control**
   - Launched a local Python HTTP server on `127.0.0.1:8088`, inspected PID and socket bindings via `ps` and `ss -tulpn`, adjusted CPU scheduling priority using `renice +5`, and terminated cleanly with `SIGTERM` (`kill -15`).

4. **`04-services/` — Managed Services with `systemd`**
   - `health-heartbeat.sh` & `health-heartbeat.service`: Custom `systemd` unit running as `appuser:appgroup` with `Restart=always` (`RestartSec=3`).
   - Verified automatic crash recovery (`kill -9` on `MainPID` triggers a new PID) and log capture via `journalctl -u health-heartbeat` (`service_verification.log`).
