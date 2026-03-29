#!/bin/bash
#Install HAProxy
apt-get update -y && apt-get install -y haproxy
# Move the file from /tmp to the real config location
mv /tmp/haproxy.cfg /etc/haproxy/haproxy.cfg
systemctl restart haproxy