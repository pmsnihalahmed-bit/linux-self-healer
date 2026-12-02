# RCA-01: Port 8080 Conflict

Issue:
'curl http://127.0.0.1/health' gave 404 and 'health-app' wouldn't start.

Debug:
- 'journalctl -u health-app -n 20 | grep "Error"' -> 'Address already in use'
- 'sudo ss -tulnp | grep 8080' -> another 'python3' process was on port 8080

Cause:
Port 8080 was already in use by another process.

Fix:
- 'sudo kill <PID>'
- 'sudo systemctl restart health-app'
- 'curl http://127.0.0.1/health' -> back to "healthy"

Prevention:
Run services only through 'systemd', not manually in the background.
