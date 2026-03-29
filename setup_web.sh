#!/bin/bash
# Install nginx
apt-get update -y && apt-get install -y nginx
# Create a simple index.html file
echo "<h1>Welcome to $(hostname)</h1>" > /var/www/html/index.html
# Restart nginx
systemctl restart nginx