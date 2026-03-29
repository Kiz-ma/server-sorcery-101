#!/bin/bash
# Create devops user
useradd -m -s /bin/bash devops
# Add devops user to sudoers
echo "devops ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/devops
chmod 0440 /etc/sudoers.d/devops
# Create .ssh directory for devops user
mkdir -p /home/devops/.ssh
chmod 700 /home/devops/.ssh
chown -R devops:devops /home/devops/.ssh
echo "Infrastructure complete: User 'devops' is ready for action."