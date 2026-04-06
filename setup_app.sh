#!/bin/bash
# Create the file
echo "I am the Application Server backend" > /home/devops/app_data.txt

# Fix permissions so the 'devops' user can read it
chown devops:devops /home/devops/app_data.txt

# Create and start the service
cat <<EOF | sudo tee /etc/systemd/system/myapp.service
[Unit]
Description=My Python App Server
After=network.target

[Service]
User=devops
WorkingDirectory=/home/devops
ExecStart=/usr/bin/python3 -m http.server 5000 --bind 0.0.0.0
Restart=always

[Install]
WantedBy=multi-user.target
EOF

sudo systemctl daemon-reload
sudo systemctl enable myapp
sudo systemctl start myapp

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

# app ufw setup

# allow requests from web servers
ufw allow from 192.168.56.11 to any port 5000
ufw allow from 192.168.56.12 to any port 5000

# enable ufw
ufw --force enable