#!/bin/bash

sudo systemctl stop health-app.service
nohup python3 -m http.server 8080 --bind 127.0.0.1 > /dev/null 2>&1 &
sudo systemctl start health-app.service
