# RCA-03: Inode Exhaustion

Issue:
Creating files in `/mnt/health-logs` failed with `No space left on device`.

Debug:
- `df -h /mnt/health-logs` -> showed 15MB of free disk space(only 1% used)
- `df -i /mnt/health-logs` -> showed `100%` -> inode usage (`1024/1024`)

Cause:
A script created over 1000 tiny empty files, using up every inode.

Fix:
- `sudo rm -f /mnt/health-logs/log_*`
- `df -i /mnt/health-logs` -> confirmed inode usage dropped back to `2%`

Prevention:
Monitor both disk space (`df -h`) and inode usage (`df -i`)
