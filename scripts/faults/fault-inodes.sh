#!/bin/bash

for i in $(seq 1 1100); do sudo touch /mnt/health-logs/log_"$i"; done

