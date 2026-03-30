#!/bin/bash
#Install HAProxy
apt-get update -y && apt-get install -y haproxy
# Move the file from /tmp to the real config location
mv /tmp/haproxy.cfg /etc/haproxy/haproxy.cfg

# Purge nginx
sudo apt-get purge -y nginx nginx-common nginx-full

# Clean up any leftover dependencies
sudo apt-get autoremove -y

# Restart HAProxy
sudo systemctl restart haproxy