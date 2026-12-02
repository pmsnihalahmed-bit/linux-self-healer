# RCA-02 : Permission Issues

Issue: 'curl http://127.0.0.1/health' -> HTTP 502 Bad Gateway from Nginx

Debug:
- 'journalctl -u health-app -n 20' -> Permission Denied
- 'sudo ls -la /opt/health-app' -> 'server.py' was owned by 'root:root' with '600' permissions

Cause:
'health-app' runs as 'svc-health'(user), so it could not read 'server.py' when ownership was changed to 'root:root' (600).

Fix:
- 'sudo chown root:svc-health /opt/health-app/server.py'
- 'sudo chmod 640 /opt/health-app/server.py'
- 'sudo systemctl restart health-app'
- 'curl http/127.0.0.1/health' -> back to 'healthy'

Prevention:
Keep app files owned by 'root:svc-health' with '640' permissions, and verify permissions after any deployment.
