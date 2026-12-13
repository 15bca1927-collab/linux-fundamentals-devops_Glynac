# Linux Fundamentals: Shell, Permissions, Processes, Services, Backups & Troubleshooting

A hands-on DevOps fundamentals project built, tested, and verified on Fedora Linux. Every module below documents the exact steps taken, what each command does, and visual proof from terminal runs.

---

## 1. Shell Scripting & Log Auditing (`01-shell/`)

### What I Did & Why
To avoid manually scanning server logs, I wrote `sys_audit.sh` to automate log analysis and system health checks.
- Used `set -euo pipefail` so the script fails immediately on errors, unset variables, or broken pipes.
- Used `grep`, `cut`, `sort`, and `uniq -c` to count `ERROR` and `WARN` entries and rank the most active IP addresses in `sample_app.log`.
- Used `df -h /` and `free -h` with `awk` to capture a live snapshot of root disk usage and available RAM.
- Added input validation (`if [[ ! -f "$LOG_FILE" ]]`) so missing files return exit code `1` instead of silently failing.

### Screenshot Explanation
![Shell Audit](screenshots/01-shell.png)
- **What this proves:** Running `./sys_audit.sh sample_app.log audit_report.txt` succeeded with exit code `0`, generated `audit_report.txt` showing 7 total entries (3 errors, 2 warnings), ranked `192.168.1.24` as the top IP, and printed live disk/memory usage. Testing with a nonexistent file failed safely with exit code `1`.

---

## 2. Users, Groups & Least-Privilege Permissions (`02-permissions/`)

### What I Did & Why
Production services should never run as `root`. I wrote `setup_permissions.sh` to enforce least-privilege access control on `/opt/demo-app`:
- Created a dedicated system group (`appgroup`) and non-login system user (`appuser` with `/usr/sbin/nologin`).
- Set ownership to `root:appgroup` (`chown -R`) and applied `chmod 2770` (`SGID`) on `/opt/demo-app` and `logs/` so newly created files automatically inherit `appgroup`.
- Restricted `/opt/demo-app/config` to `750` and config files to `640` so `appuser` can read what it needs but cannot modify or delete configuration files.

### Screenshot Explanation
![Permissions](screenshots/02-permissions.png)
- **What this proves:** `id appuser` confirms group membership, `ls -ld` confirms `drwxrws---` (`SGID` active), `sudo -u appuser cat /opt/demo-app/health.txt` succeeds (`app ready`), and `sudo -u appuser touch /opt/demo-app/config/test.txt` is blocked with `Permission denied`.

---

## 3. Process Management & Priority Control (`03-processes/`)

### What I Did & Why
To practice inspecting and controlling live workloads, I wrote `process_demo.sh` to launch a local Python HTTP server on `127.0.0.1:8088` in the background:
- Used `ps` and `ss -tulpn` to identify the process ID (PID) and confirm it was listening on port `8088`.
- Used `sudo renice +5 -p "$PID"` to lower its CPU scheduling priority (changing its `NI` value from `0` to `5`).
- Used `kill -15` (`SIGTERM`) to stop the process gracefully rather than force-killing it with `SIGKILL`.

### Screenshot Explanation
![Processes](screenshots/03-processes.png)
- **What this proves:** Port `8088` was bound by `python3`, `renice +5` updated the process priority (`NI` = `5`, `STAT` = `SN`), and `SIGTERM` terminated the process cleanly with no leftover process running.

---

## 4. Managed Background Services with `systemd` (`04-services/`)

### What I Did & Why
Running a script in a terminal stops when the session closes or if the script crashes. I turned `health-heartbeat.sh` into a managed `systemd` service (`health-heartbeat.service`):
- Configured the unit to run as `User=appuser` and `Group=appgroup` (least privilege).
- Enabled `Restart=always` and `RestartSec=3` so `systemd` automatically recovers the service after a crash.
- Tested crash recovery by killing the active `MainPID` with `kill -9` and verifying `systemd` spawned a brand-new PID and logged output to `journald`.

### Screenshot Explanation
![Systemd Service](screenshots/04-services.png)
- **What this proves:** `systemctl status health-heartbeat` shows `Active: active (running)` under `appuser`, and `journalctl -u health-heartbeat` displays timestamped `heartbeat ok` entries confirming the service is healthy and logging properly.

---

## 5. Automated Timestamped Backup Script (`05-backup/`)

### What I Did & Why
I created `backup.sh` to generate compressed `.tar.gz` archives of a target directory without ever overwriting previous backups:
- Captured the current date and time using `date '+%Y-%m-%d_%H-%M-%S'` to build a unique filename (`backup_<timestamp>.tar.gz`) on every run.
- Validated that the source directory exists before archiving and created the destination `archives/` folder automatically (`mkdir -p`).
- Used `tar -czf` with `-C` so the archive stores clean relative paths.

### Screenshot Explanation
![Backup Script](screenshots/05-backup.png)
- **What this proves:** Running `./backup.sh` twice (2 seconds apart) completed with zero errors and produced two distinct, timestamped `.tar.gz` archives in `05-backup/archives/`.

---

## 6. Broken-Service Troubleshooting Runbook (`06-runbook/`)

### What I Did & Why
To demonstrate incident diagnosis using only the core Linux tools covered in this task (`systemctl`, `journalctl`, `ls -l`, `chmod`, `ps`), I simulated a common production failure by removing execute permissions (`chmod 644`) from `/usr/local/bin/health-heartbeat.sh` and documented the full diagnosis and fix in [`06-runbook/RUNBOOK.md`](06-runbook/RUNBOOK.md).

### Screenshot Explanations

#### Diagnosis (Broken State)
![Broken Service Diagnosis](screenshots/06-runbook-broken.png)
- **What this proves:** `systemctl status` shows the service stuck in an `activating (auto-restart)` loop failing with `status=203/EXEC`. `journalctl` pinpoints the exact error (`Unable to locate executable '/usr/local/bin/health-heartbeat.sh': Permission denied`), and `ls -l` confirms the root cause: mode `-rw-r--r--` (`644`) is missing the execute (`x`) bit.

#### Resolution (Fixed State)
![Fixed Service Verification](screenshots/06-runbook-fixed.png)
- **What this proves:** After restoring execute permissions with `sudo chmod 755 /usr/local/bin/health-heartbeat.sh` and restarting the unit, `systemctl status` confirms `Active: active (running)` and `ps -u appuser` verifies the process is running cleanly under `appuser`.
