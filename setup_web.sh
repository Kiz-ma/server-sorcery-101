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

# ssh setup
sudo -u devops bash <<EOF
mkdir -p /home/devops/.ssh
chmod 700 /home/devops/.ssh

# Wait up to 10 seconds for the LB to drop the key (in case of race conditions)
for i in {1..10}; do
    if [ -f /vagrant/lb_key.pub ]; then
        cat /vagrant/lb_key.pub >> /home/devops/.ssh/authorized_keys
        break
    fi
    sleep 1
done

# Clean up duplicates and set permissions
sort -u /home/devops/.ssh/authorized_keys -o /home/devops/.ssh/authorized_keys
chmod 600 /home/devops/.ssh/authorized_keys
EOF

# web ufw setup
ufw allow from 192.168.56.10 to any port 80

# enable ufw
ufw --force enable

# Ensure the web files are readable by Nginx
chmod 644 /var/www/html/index.html