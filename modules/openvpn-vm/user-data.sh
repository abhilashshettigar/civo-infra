#!/bin/bash
set -e

# Update system
apt-get update
apt-get upgrade -y

# Install OpenVPN and Easy-RSA
apt-get install -y openvpn easy-rsa iptables-persistent

# Enable IP forwarding
echo "net.ipv4.ip_forward=1" >> /etc/sysctl.conf
sysctl -p

# Set up Easy-RSA
make-cadir ~/openvpn-ca
cd ~/openvpn-ca

# Initialize PKI
cat << 'EOF' > vars
set_var EASYRSA_REQ_COUNTRY    "US"
set_var EASYRSA_REQ_PROVINCE   "California"
set_var EASYRSA_REQ_CITY       "San Francisco"
set_var EASYRSA_REQ_ORG        "CivoVPN"
set_var EASYRSA_REQ_EMAIL      "abhilashshettigar@gmail.com"
set_var EASYRSA_REQ_OU         "Community"
set_var EASYRSA_ALGO           "ec"
set_var EASYRSA_DIGEST         "sha512"
EOF

./easyrsa init-pki
./easyrsa --batch build-ca nopass
./easyrsa gen-dh
./easyrsa build-server-full server nopass
./easyrsa build-client-full client1 nopass
openvpn --genkey secret pki/ta.key

# Copy certificates and keys to OpenVPN directory
cp pki/ca.crt pki/private/ca.key pki/dh.pem pki/issued/server.crt pki/private/server.key pki/ta.key /etc/openvpn/

# Create OpenVPN server configuration with split tunneling
cat << 'EOF' > /etc/openvpn/server.conf
port 1194
proto udp
dev tun
ca ca.crt
cert server.crt
key server.key
dh dh.pem
auth SHA512
tls-crypt ta.key
topology subnet
server ${VPN_CLIENT_NETWORK_BASE} ${VPN_CLIENT_NETWORK_MASK}
# Split tunneling: only route specific networks through VPN
# Route Civo private network (K3s cluster nodes and services)
push "route 192.168.1.0 255.255.255.0"
# Route other Civo internal ranges if needed
push "route 10.0.0.0 255.0.0.0"
push "route 172.16.0.0 255.240.0.0"
# DNS for private resources
push "dhcp-option DNS 8.8.8.8"
push "dhcp-option DNS 8.8.4.4"
keepalive 10 120
cipher AES-256-GCM
user nobody
group nogroup
persist-key
persist-tun
status /var/log/openvpn/openvpn-status.log
log-append /var/log/openvpn/openvpn.log
verb 3
explicit-exit-notify 1
EOF

# Create log directory
mkdir -p /var/log/openvpn

# Get the public IP and private IP
PUBLIC_IP=$(curl -s http://169.254.169.254/latest/meta-data/public-ipv4)
PRIVATE_IP=$(curl -s http://169.254.169.254/latest/meta-data/local-ipv4)

# Configure NAT for VPN clients
iptables -t nat -A POSTROUTING -s ${VPN_CLIENT_NETWORK_CIDR} -o eth0 -j MASQUERADE
iptables -A FORWARD -i tun0 -o eth0 -j ACCEPT
iptables -A FORWARD -i eth0 -o tun0 -m state --state RELATED,ESTABLISHED -j ACCEPT

# Save iptables rules
netfilter-persistent save

# Enable and start OpenVPN
systemctl enable openvpn@server
systemctl start openvpn@server

# Create client configuration
mkdir -p ~/client-configs
cat << EOF > ~/client-configs/client1.ovpn
client
dev tun
proto udp
remote $PUBLIC_IP 1194
resolv-retry infinite
nobind
user nobody
group nogroup
persist-key
persist-tun
remote-cert-tls server
auth SHA512
cipher AES-256-GCM
verb 3
key-direction 1
<ca>
$(cat /etc/openvpn/ca.crt)
</ca>
<cert>
$(cat ~/openvpn-ca/pki/issued/client1.crt)
</cert>
<key>
$(cat ~/openvpn-ca/pki/private/client1.key)
</key>
<tls-crypt>
$(cat /etc/openvpn/ta.key)
</tls-crypt>
EOF

echo "OpenVPN installation and configuration completed!"
echo "Client configuration available at: ~/client-configs/client1.ovpn"
