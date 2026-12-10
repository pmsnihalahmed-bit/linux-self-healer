# Linux Service Self-Healer & RCA Lab

![CI](https://github.com/pmsnihalahmed-bit/linux-self-healer/actions/workflows/ci.yml/badge.svg)

A hands-on Linux system administration lab built on Ubuntu 24.04 LTS. It runs a least-privilege Python health service behind an Nginx reverse proxy with `systemd` auto-recovery and a custom watchdog timer, documents 5 real-world outage Root Cause Analyses (RCAs), and includes a containerized Docker Compose stack validated by GitHub Actions CI.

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
| Port 8080 Conflict | `sudo ss -tulpn \| grep 8080` | [RCA-01](./rca-logs/rca-01-port-conflict.md) |
| Broken File Permissions | `sudo ls -la /opt/health-app/` | [RCA-02](./rca-logs/rca-02-permissions.md) |
| Inode Exhaustion | `df -i /mnt/health-logs` | [RCA-03](./rca-logs/rca-03-inode-exhaustion.md) |
| Firewall Block (Port 80) | `sudo iptables -L INPUT -n --line-numbers` | [RCA-04](./rca-logs/rca-04-firewall-block.md) |
| Deleted Open File ("Ghost Disk Space") | `sudo lsof +L1 /mnt/health-logs` | [RCA-05](./rca-logs/rca-05-deleted-open-file.md) |

## Docker & Compose Setup

* **App Container:** Non-root `python:3.12-slim` image running as `svc-health` with a built-in `HEALTHCHECK` on `/health`.
* **Reverse Proxy:** `nginx:alpine` exposed on host port `8081`, routing traffic to `health-app:8080` over a private Docker bridge network (backend port `8080` is not exposed to the host).

```bash
docker compose up -d --build
curl -i [http://127.0.0.1:8081/health]
docker compose down
```

## CI/CD Pipeline (GitHub Actions)

Every push triggers `.github/workflows/ci.yml`, which automatically:
* Lints all Bash scripts using `shellcheck`.
* Builds the Docker image and brings up the Docker Compose stack.
* Verifies the `/health` endpoint returns HTTP `200 OK` before tearing down the stack.

## How to Test (Bare-Metal VM)

Trigger a simulated fault (example: broken file permissions):

```bash
./scripts/faults/fault_permissions.sh
```

Check the endpoint through Nginx (returns `502 Bad Gateway` while down):

```bash
curl -i [http://127.0.0.1/health]
```

Inspect service and watchdog logs:

```bash
sudo journalctl -u health-app -n 15 --no-pager
sudo journalctl -t health-watchdog -n 10 --no-pager
```
