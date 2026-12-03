# RCA-05 : Deleted Open File (Ghost Disk Space)

Issue:
`df -h /mnt/health-logs` showed the disk was almost full, even though `ls -la /mnt/health-logs` showed no files taking up sapce.

Debug:
- `df -h /mnt/health-logs` -> showed disk usage around ~90%
- `ls -la /mnt/health-logs` -> `big.log` was already gone
- `sudo lsof +L1 /mnt/health-logs` -> showed a `tail` process still holding `/mnt/health-logs/big.log`

Cause:
`big.log` was deleted with `rm` while a background `tail -f` process was still reading it.

Fix:
- Stopped the process holding the file: `kill <PID>`
- Checked `df -h /mnt/health-logs` -> disk usage dropped back to `1%`

Prevention:
Do not delelte the active log files with `rm`. Empty them safely with `truncate -s 0 <`file`> or set up `logrotate` so diskspace is released properly.
