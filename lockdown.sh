# if /etc/ssh/sshd_config does not contain "AllowUsers", add it with the devops user
if ! grep -q "^AllowUsers" /etc/ssh/sshd_config; then
    echo "AllowUsers devops" >> /etc/ssh/sshd_config
else
    sed -i 's/^AllowUsers.*/AllowUsers devops/' /etc/ssh/sshd_config
fi

# restart ssh to apply changes
systemctl reload ssh

# Clean up the provisioner file so the next user can write here
rm -f /tmp/vagrant-shell