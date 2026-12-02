# RCA-04: Firewall Port 80 Block

Issue:
`curl -m http://127.0.0.1/health` hung and timed out with no response.

Debug:
- `sudo ss -tulnp | grep :80` -> Confirmed Nginx was up and running on port 80
- `sudo iptables -L INPUT -n --line-numbers` -> found rule `1` dropping all TCP traffic.

Cause:
An `iptables INPUT` rule silently dropped incoming packets on port 80, which made requests hang instead of returning an error.

Fix:
- `sudo iptables -D INPUT 1`
- `curl http://127.0.0.1/health` -> immediately returned healthy

Prevention:
Review firewall rules before applying them, and test the server right after making firewall changes.
