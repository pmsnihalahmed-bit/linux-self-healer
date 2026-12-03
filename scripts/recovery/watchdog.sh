#!/usr/bin/env bash

set -euo pipefail

TAG="healthy-watchdog"

# check if the public health endpoint is responding

if ! curl -sf --max-time 3 http://127.0.0.1/health > /dev/null; then
	FIXED=0

	if ! systemctl is-active --quiet health-app; then
		systemctl restart health-app
		logger -t "$TAG" "CRITICAL: health-app was down. Restarted."
		FIXED=1
	fi

	if ! systemctl is-active --quiet nginx; then
		systemctl restart nginx 
		logger -t "$TAG" "CRITICIAL: nginx was down. Restarted."
		FIXED=1
	fi
	if [[ "$FIXED" -eq 0 ]]; then
		logger -t "$TAG" "ALERT: /health failed, but both services are active."
	fi
fi
# Checking Inode Usage on /mnt/health-logs

if mountpoint -q /mnt/health-logs; then
	INODE_PCT=$(df -i /mnt/health-logs | awk 'NR==2 {gsub("%",""); print $5}')
	if [[ "$INODE_PCT" -ge 80 ]]; then
		logger -t "$TAG" "WARNING: /mnt/health-logs inode usage is at ${INODE_PCT}%."
	fi
fi

