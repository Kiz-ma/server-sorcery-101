#!/bin/bash
echo "Waiting for apt lock to be released..."
until flock -n /var/lib/apt/lists/lock true 2>/dev/null; do
    sleep 1
done
echo "Apt is ready. Proceeding with provisions."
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

# ssh setup
sudo -u devops bash <<EOF
if [ ! -f /home/devops/.ssh/id_ed25519 ]; then
    ssh-keygen -t ed25519 -N "" -f /home/devops/.ssh/id_ed25519
fi

cp /home/devops/.ssh/id_ed25519.pub /vagrant/lb_key.pub
EOF

cat <<EOF | sudo tee -a /etc/hosts
192.168.56.11 web01
192.168.56.12 web02
192.168.56.13 app01
EOF

# lb ufw setup

# allow from web servers
ufw allow 80/tcp

# allow HAProxy stats page
ufw allow 8080/tcp

# enable ufw
ufw --force enable