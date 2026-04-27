# Server Sorcery 101

Quick setup guide for anyone that wants to deploy this on their own host

## Prerequisites

- Vagrant
- VirtualBox
- OpenVPN Client

## Setup

Boot up the VMs with Vagrant
```bash
vagrant up
```

Once lb01 has generated its client.ovpn file, import it into your OpenVPN client.

When app01 if finished deploying and you are connected to the VPN, you can access the services via the following URLs:

- http://10.8.0.1 (lb01 serving nginx from web01/02)
- http://10.8.0.1:19999 (lb01 netdata dashboard with info from all VMs)
- http://10.8.0.1:8080 (haproxy stats page from lb01)

## SSHing into machines
After setting the machines up, you can SSH into them with OpenSSH like so:
```bash
ssh -i .\.vagrant\machines\MACHINE_NAME\virtualbox\private_key devops@MACHINE_IP
```

For convenience I've also kept the vagrant user with a password of "vagrant" available for quicker access.

```bash
vagrant ssh MACHINE_NAME
```