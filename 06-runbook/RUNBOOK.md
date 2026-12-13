# Troubleshooting Runbook: Broken `health-heartbeat.service`

## Symptom
`health-heartbeat.service` fails to start or enters an `activating (auto-restart)` loop.

## Diagnosis (Using Only Core Linux Tools)
1. **Check service state:**

       systemctl status health-heartbeat --no-pager

   *Finding:* Service fails with `status=203/EXEC`, indicating `systemd` could not execute the target script.

2. **Inspect service logs:**

       sudo journalctl -u health-heartbeat -n 10 --no-pager

   *Finding:* Logs report `Unable to locate executable '/usr/local/bin/health-heartbeat.sh': Permission denied` at step `EXEC`.

3. **Inspect file permissions:**

       ls -l /usr/local/bin/health-heartbeat.sh

   *Finding:* File mode is `-rw-r--r--` (`644`), missing the execute (`x`) bit required for `appuser` to run it.

## Resolution
1. **Restore execute permissions:**

       sudo chmod 755 /usr/local/bin/health-heartbeat.sh

2. **Restart the service:**

       sudo systemctl restart health-heartbeat

## Verification

    systemctl status health-heartbeat --no-pager
    ps -u appuser -o pid,user,stat,cmd

*Result:* Service reports `Active: active (running)` and `ps` confirms the process is running under `appuser`.
