#!/bin/bash

sudo fallocate -l 14M /mnt/health-logs/big.log 
tail -f /mnt/health-logs/big.log > /dev/null 2>&1 &
sleep 1
sudo rm /mnt/health-logs/big.log
