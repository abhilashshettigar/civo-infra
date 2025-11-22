# VPN Access Guide

## Quick Start: Accessing Your Private K3s Cluster

### Prerequisites
- Infrastructure deployed via Terraform
- OpenVPN client installed on your machine
  - **macOS**: [Tunnelblick](https://tunnelblick.net/) or `brew install openvpn`
  - **Linux**: `sudo apt install openvpn` or `sudo yum install openvpn`
  - **Windows**: [OpenVPN GUI](https://openvpn.net/community-downloads/)

## Step 1: Get OpenVPN Configuration

### Option A: Retrieve via SSH (from allowed IP 106.222.203.217)
```bash
# Get OpenVPN server IP
VPN_IP=$(terraform output -raw openvpn_public_ip)

# SSH into the server
ssh root@$VPN_IP

# Display the client configuration
cat ~/client-configs/client1.ovpn
```

Copy the entire content and save it as `client1.ovpn` on your local machine.

### Option B: Use SCP to Download
```bash
# Download the config file directly
scp root@$(terraform output -raw openvpn_public_ip):~/client-configs/client1.ovpn ./client1.ovpn
```

## Step 2: Connect to VPN

### Using OpenVPN CLI (Linux/macOS)
```bash
sudo openvpn --config client1.ovpn
```

### Using Tunnelblick (macOS)
1. Double-click `client1.ovpn`
2. Click "Connect" in Tunnelblick menu

### Using OpenVPN GUI (Windows)
1. Copy `client1.ovpn` to `C:\Program Files\OpenVPN\config\`
2. Right-click OpenVPN GUI → Connect

## Step 3: Verify VPN Connection

```bash
# Check for tun0 interface
ip addr show tun0

# Expected output:
# tun0: <POINTOPOINT,MULTICAST,NOARP,UP,LOWER_UP>
#     inet 10.8.0.6/24 scope global tun0

# Ping VPN gateway
ping 10.8.0.1
```

## Step 4: Access K3s Cluster

```bash
# Set kubeconfig
export KUBECONFIG=$(pwd)/kubeconfig-k3s-cluster.yaml

# Verify cluster access
kubectl get nodes
kubectl cluster-info

# Expected output:
# NAME                                            STATUS   ROLES    AGE   VERSION
# think-lab-prod-k3s-cluster-node-pool-xxxx-xxx   Ready    <none>   1h    v1.x.x
```

## Troubleshooting

### Cannot SSH to OpenVPN Server
**Problem**: `Connection refused` or `Connection timed out`

**Solution**: 
- Verify you're connecting from IP `106.222.203.217`
- Check firewall rules: `terraform state show module.firewall.civo_firewall_rule.ssh`
- Temporarily add your current IP to `allowed_ssh_cidr` in `terraform.tfvars` and reapply

```bash
# Check your current IP
curl ifconfig.me

# Update terraform.tfvars
allowed_ssh_cidr = ["106.222.203.217/32", "YOUR_CURRENT_IP/32"]

# Apply changes
terraform apply
```

### VPN Connects but kubectl Fails
**Problem**: `Unable to connect to the server: dial tcp X.X.X.X:6443: i/o timeout`

**Solution**:
1. Verify VPN is connected: `ip addr show tun0`
2. Check VPN routes: `ip route | grep tun0`
3. Verify K8s API endpoint: `terraform output k3s_api_endpoint`
4. Test connectivity: `curl -k https://$(terraform output -raw k3s_api_endpoint)/healthz`

### VPN Connects but Routes Not Working
**Problem**: Can access public internet but not K8s

**Check OpenVPN push routes:**
```bash
ssh root@$VPN_IP
grep "push" /etc/openvpn/server.conf

# Should see:
# push "route 192.168.1.0 255.255.255.0"
# push "route 10.0.0.0 255.0.0.0"
# push "route 172.16.0.0 255.240.0.0"
```

**Restart OpenVPN if routes are correct:**
```bash
sudo systemctl restart openvpn@server
# Then reconnect your VPN client
```

### Public Websites Not Accessible
**Problem**: After connecting to VPN, public websites don't work

**Solution**: This shouldn't happen with split tunneling, but verify:
```bash
# Check if redirect-gateway is set (should NOT be)
ssh root@$VPN_IP
grep "redirect-gateway" /etc/openvpn/server.conf

# If found, remove it and restart:
sed -i '/redirect-gateway/d' /etc/openvpn/server.conf
systemctl restart openvpn@server
```

## Network Architecture

```
Your Computer (10.8.0.6)
         |
         | VPN Tunnel (1194/UDP)
         |
    [OpenVPN VM] (10.8.0.1)
         |
         | Private Network Routes:
         | - 10.0.0.0/8
         | - 172.16.0.0/12
         | - 192.168.1.0/24
         |
    [K3s Cluster] (Private IPs)
         |
         | Firewall Rules:
         | - Port 6443: Only 10.8.0.0/24 (VPN)
         | - Port 80/443: 0.0.0.0/0 (Public)
         |
    [Internet] (Public Access)
```

## Security Notes

### What's Protected
✅ **SSH Access**: Only from `106.222.203.217/32`  
✅ **K8s API (6443)**: Only from VPN network `10.8.0.0/24`  
✅ **VPN-Only Services**: Use ingress annotations for additional protection

### What's Public
🌐 **HTTP/HTTPS (80/443)**: Public websites and services  
🌐 **OpenVPN (1194/UDP)**: VPN connection endpoint (secured by certificates)

### Best Practices
1. **Keep VPN Config Secure**: The `.ovpn` file contains certificates - treat it like a password
2. **Use Strong SSH Keys**: Rotate regularly
3. **Monitor VPN Access**: Check `/var/log/openvpn/openvpn.log` periodically
4. **Limit SSH IPs**: Only add trusted IPs to `allowed_ssh_cidr`
5. **Separate Client Configs**: Create unique `.ovpn` files for each user/device

## Creating Additional VPN Clients

```bash
# SSH to OpenVPN server
ssh root@$(terraform output -raw openvpn_public_ip)

# Navigate to Easy-RSA directory
cd ~/openvpn-ca

# Create new client certificate
./easyrsa build-client-full client2 nopass

# Get public IP
PUBLIC_IP=$(curl -s http://169.254.169.254/latest/meta-data/public-ipv4)

# Generate client config
cat << EOF > ~/client-configs/client2.ovpn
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
$(cat ~/openvpn-ca/pki/issued/client2.crt)
</cert>
<key>
$(cat ~/openvpn-ca/pki/private/client2.key)
</key>
<tls-crypt>
$(cat /etc/openvpn/ta.key)
</tls-crypt>
EOF

# View the config
cat ~/client-configs/client2.ovpn
```

## Revoking VPN Access

```bash
# SSH to OpenVPN server
ssh root@$(terraform output -raw openvpn_public_ip)

# Revoke certificate
cd ~/openvpn-ca
./easyrsa revoke client2
./easyrsa gen-crl

# Update OpenVPN to use CRL
cp pki/crl.pem /etc/openvpn/
echo "crl-verify /etc/openvpn/crl.pem" >> /etc/openvpn/server.conf
systemctl restart openvpn@server
```

## Support

For issues:
- Check logs: `tail -f /var/log/openvpn/openvpn.log` (on VPN server)
- Verify firewall: `terraform state list | grep firewall_rule`
- Test connectivity: `nc -zv <k8s-api-ip> 6443` (with VPN connected)

## Quick Reference Commands

```bash
# Get VPN server IP
terraform output openvpn_public_ip

# Get K8s API endpoint
terraform output k3s_api_endpoint

# Export kubeconfig
export KUBECONFIG=$(pwd)/kubeconfig-k3s-cluster.yaml

# View all outputs
terraform output

# Check VPN status (on server)
ssh root@$(terraform output -raw openvpn_public_ip) "systemctl status openvpn@server"

# View active VPN connections (on server)
ssh root@$(terraform output -raw openvpn_public_ip) "cat /var/log/openvpn/openvpn-status.log"
```
