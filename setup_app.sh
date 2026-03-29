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