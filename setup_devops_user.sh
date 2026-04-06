#!/bin/bash
# Create devops user
useradd -m -s /bin/bash devops
# Add devops user to sudoers
echo "devops ALL=(ALL) ALL" > /etc/sudoers.d/devops
chmod 0440 /etc/sudoers.d/devops
# Create .ssh directory for devops user
mkdir -p /home/devops/.ssh
chmod 700 /home/devops/.ssh
chown -R devops:devops /home/devops/.ssh

echo -e "devops:devops\nvagrant:vagrant" | chpasswd

echo "Infrastructure complete: User 'devops' is ready for action."

# SSH policies

# change /etc/ssh/sshd_config to disable password authentication
sed -i 's/^#*PasswordAuthentication.*/PasswordAuthentication no/' /etc/ssh/sshd_config

# change /etc/ssh/sshd_config to disable root login
sed -i 's/^#*PermitRootLogin.*/PermitRootLogin no/' /etc/ssh/sshd_config

# if /etc/ssh/sshd_config does not contain "AllowUsers", add it with the devops user
if ! grep -q "^AllowUsers" /etc/ssh/sshd_config; then
    echo "AllowUsers devops" >> /etc/ssh/sshd_config
else
    sed -i 's/^AllowUsers.*/AllowUsers devops/' /etc/ssh/sshd_config
fi

# Copy the ssh keys from the vagrant user to the devops user to redirect vagrant login to devops
cp /home/vagrant/.ssh/authorized_keys /home/devops/.ssh/authorized_keys
chown -R devops:devops /home/devops/.ssh

# restart ssh to apply changes
systemctl restart ssh

# Global firewall setup

# install ufw 
apt-get update -y
apt-get install -y ufw

# block incoming traffic by default
ufw default deny incoming

# allow port 22 AKA ssh
ufw allow 22/tcp

# endable ufw
ufw --force enable

# UMASK setup

# change umask to 027 for all new users
sed -i 's/^UMASK.*/UMASK 027/' /etc/login.defs

# if /etc/profile does not contain "umask", add it with the value 027
if grep -q "umask" /etc/profile; then
    sed -i 's/^umask.*/umask 027/' /etc/profile
else
    echo "umask 027" >> /etc/profile
fi

## Security updates setup

# Install unattended-upgrades
apt-get install -y unattended-upgrades

# Enable automatic updates every day
cat <<EOF > /etc/apt/apt.conf.d/20auto-upgrades
APT::Periodic::Update-Package-Lists "1";
APT::Periodic::Unattended-Upgrade "1";
EOF

# Disable ipv6 on current session
sysctl -w net.ipv6.conf.all.disable_ipv6=1
sysctl -w net.ipv6.conf.default.disable_ipv6=1
sysctl -w net.ipv6.conf.lo.disable_ipv6=1

# Disable ipv6 on boot
cat <<EOF > /etc/sysctl.d/99-disable-ipv6.conf
net.ipv6.conf.all.disable_ipv6 = 1
net.ipv6.conf.default.disable_ipv6 = 1
net.ipv6.conf.lo.disable_ipv6 = 1
EOF