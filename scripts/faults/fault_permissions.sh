#!/bin/bash

sudo chown root:root /opt/health-app/server.py
sudo chmod 600 /opt/health-app/server.py
sudo systemctl restart health-app
