#!/bin/bash
echo "Waiting for apt lock to be released..."
until flock -n /var/lib/apt/lists/lock true 2>/dev/null; do
    sleep 1
done
echo "Apt is ready. Proceeding with provisions."
# Create devops user
if ! id -u devops >/dev/null 2>&1; then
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
fi

# Make devops not need a password for sudo for the provisioning
echo "devops ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/devops

# SSH policies

rm -rf /etc/ssh/sshd_config.d/

mv /etc/ssh/sshd_config /etc/ssh/sshd_config.bak

cat <<EOF > /etc/ssh/sshd_config
Protocol 2
HostKey /etc/ssh/ssh_host_rsa_key
HostKey /etc/ssh/ssh_host_ecdsa_key
HostKey /etc/ssh/ssh_host_ed25519_key

# ONLY allow the devops user
AllowUsers devops

# STRICTLY Key-Only Authentication
PasswordAuthentication no
KbdInteractiveAuthentication no
PubkeyAuthentication yes
AuthenticationMethods publickey

# Security Policies
PermitRootLogin no
X11Forwarding no
MaxAuthTries 3
UsePAM yes

# Logging
SyslogFacility AUTHPRIV
LogLevel INFO

# Subsystem
Subsystem sftp /usr/lib/openssh/sftp-server
UseDNS no
EOF

systemctl restart ssh

# change /etc/ssh/sshd_config to disable root login
sed -i 's/^#*PermitRootLogin.*/PermitRootLogin no/' /etc/ssh/sshd_config

# Copy the ssh keys from the vagrant user to the devops user to redirect vagrant login to devops
cp /home/vagrant/.ssh/authorized_keys /home/devops/.ssh/authorized_keys
chown -R devops:devops /home/devops/.ssh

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

# Fail2Ban setup

# Install fail2ban
apt-get install -y fail2ban

# Create config gile
cat <<EOF > /etc/fail2ban/jail.local
[DEFAULT]
bantime = 10m
findtime = 10m
maxretry = 5

[sshd]
enabled = true
port = ssh
filter = sshd
logpath = /var/log/auth.log
EOF

# Restart fail2ban
systemctl restart fail2ban

# MUST BE LAST - Add devops user to sudoers and require password for sudo
echo "devops ALL=(ALL) ALL" > /etc/sudoers.d/devops
chmod 0440 /etc/sudoers.d/devops

if ! grep -q "exec sudo su - devops" /home/vagrant/.bashrc; then
    cat <<EOF >> /home/vagrant/.bashrc
if [[ \$- == *i* ]]; then
    exec sudo su - devops
fi
EOF
fi