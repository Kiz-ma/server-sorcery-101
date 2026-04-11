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

# allow from web servers through the VPN
ufw allow from 10.8.0.0/24 to any port 80 proto tcp

# allow HAProxy stats page
ufw allow 8080/tcp

# allow VPN port
ufw allow 1194/udp

# enable ufw
ufw --force enable

# OpenVPN setup

# Install OpenVPN and easy-rsa
sudo apt install -y openvpn easy-rsa

# Enable IP forwarding
echo 1 | sudo tee /proc/sys/net/ipv4/ip_forward
sudo sed -i 's/#net.ipv4.ip_forward=1/net.ipv4.ip_forward=1/' /etc/sysctl.conf

# VPN Key Generation

# Copy the templates from the system to our working folder
make-cadir /etc/openvpn/easy-rsa
cd /etc/openvpn/easy-rsa
# Tell Easy-RSA to run in automated mode
export EASYRSA_BATCH=1
# Create the CA
./easyrsa init-pki
./easyrsa build-ca nopass
# Generate the server certificate
./easyrsa gen-req server nopass
./easyrsa sign-req server server
# Generate the Diffie-Hellman Secret
./easyrsa gen-dh
# Generate the TLS-Auth Key
openvpn --genkey --secret ta.key
# Generate client key
./easyrsa gen-req client1 nopass
./easyrsa sign-req client client1

# Copy the keys to the main OpenVPN folder for easier access
cp pki/ca.crt pki/issued/server.crt pki/private/server.key pki/dh.pem ta.key /etc/openvpn/

# Build the server.conf file
cat <<EOF > /etc/openvpn/server.conf
port 1194
proto udp
dev tun

ca ca.crt
cert server.crt
key server.key
dh dh.pem
tls-auth ta.key 0

server 10.8.0.0 255.255.255.0
push "route 192.168.56.0 255.255.255.0"

cipher AES-256-CBC
auth SHA256
user nobody
group nogroup
persist-key
persist-tun

status openvpn-status.log
verb 3
EOF

# Start the OpenVPN service
systemctl start openvpn@server
systemctl enable openvpn@server

# Add the Routing Rule (NAT)
iptables -t nat -A POSTROUTING -s 10.8.0.0/24 -o eth1 -j MASQUERADE

# Create the base template
cat <<EOF > /etc/openvpn/client_template.txt
client
dev tun
proto udp
remote 127.0.0.1 1194
resolv-retry infinite
nobind
persist-key
persist-tun
remote-cert-tls server
cipher AES-256-CBC
auth SHA256
key-direction 1
verb 3
EOF

# Glue everything together into one file!
{
    cat /etc/openvpn/client_template.txt
    echo "<ca>"
    cat /etc/openvpn/easy-rsa/pki/ca.crt
    echo "</ca>"
    echo "<cert>"
    cat /etc/openvpn/easy-rsa/pki/issued/client1.crt
    echo "</cert>"
    echo "<key>"
    cat /etc/openvpn/easy-rsa/pki/private/client1.key
    echo "</key>"
    echo "<tls-auth>"
    cat /etc/openvpn/ta.key
    echo "</tls-auth>"
} > /vagrant/client1.ovpn

# Ensure permissions are secure
chmod 600 /vagrant/client1.ovpn
