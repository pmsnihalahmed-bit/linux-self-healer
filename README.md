# Linux Service Self-Healer & RCA Lab

Ubuntu 24.04 LTS is the foundation of this practical Linux system management lab. It employs a custom watchdog timer and `systemd` for automated recovery, runs a least-privilege Python health service behind a Nginx reverse proxy, and records five real-world outage simulations using Root Cause Analyses (RCAs).

## Architecture

```text
Client -> Nginx (:80) -> Python Health App (127.0.0.1:8080, user: svc-health)
                                ^
                                | (auto-restart on failure)
                       systemd (health-app.service)

systemd timer (1m) -> watchdog.sh -> checks /health, nginx, inodes -> journald
```

## Simulated Faults & RCAs

| Fault | Main Debug Command | RCA |
| --- | --- | --- |
| Port 8080 Conflict | `sudo ss -tulpn | grep 8080` | [RCA-01] |
| Broken File Permissions | `sudo ls -la /opt/health-app/` | [RCA-02] |
| Inode Exhaustion | `df -i /mnt/health-logs` | [RCA-03] |
| Firewall Block (Port 80) | `sudo iptables -L INPUT -n --line-numbers` | [RCA-04] |
| Deleted Open File ("Ghost Disk Space") | `sudo lsof +L1 /mnt/health-logs` | [RCA-05] |

## How to Test

Trigger a simulated fault (example: broken file permissions):

```bash
./scripts/faults/fault_permissions.sh
```

Check the endpoint through Nginx (returns `502 Bad Gateway` while down):

```bash
curl -i [http://127.0.0.1/health](http://127.0.0.1/health)
```

Inspect service and watchdog logs:

```bash
sudo journalctl -u health-app -n 15 --no-pager
sudo journalctl -t health-watchdog -n 10 --no-pager
```

```

```
