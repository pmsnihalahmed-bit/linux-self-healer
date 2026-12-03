# Linux Service Self-Healer & RCA Lab

A hands on Linux system administration lab built in Ubuntu 24.04 LTS. It runs a least privilege Python health service behind an Nginx reverse proxy, uses 1systemd` and a custom watchdog timer for automatic recovery and it also implements 5 real world production outage simulations with Root Cause Analysis (RCAs).

## Architecture

```text
Client -> Nginx (:80) -> Python Health App (127.0.0.1:8080, user: svc-health)
                                   ^
                                   |
                                   | (auto-restart on failure)
                          systemd (health-app.service)\

systemd timer(1m) -> watchdog.sh -> checks /health, nginx, inodes -> journald
