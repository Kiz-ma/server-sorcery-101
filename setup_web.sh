#!/bin/bash
# Install nginx
apt-get update -y && apt-get install -y nginx

# New nginx config
cat <<EOF | sudo tee /etc/nginx/sites-available/default
server {
    listen 80;
    
    location / {
        root /var/www/html;
        index index.html index.htm;
    }

    location /api/ {
        proxy_pass http://192.168.56.13:5000/;
    }
}
EOF

# Create a simple index.html file
echo "<h1>Welcome to $(hostname)</h1>" > /var/www/html/index.html
# Restart nginx
systemctl restart nginx