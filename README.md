# Civo Infrastructure with Terraform

This Terraform project provisions a complete infrastructure on Civo Cloud, including:
- **OpenVPN VM**: A secure VPN server for accessing private resources
- **K3s Kubernetes Cluster**: A lightweight Kubernetes cluster with configurable node types
- **Object Store**: S3-compatible storage for Terraform state
- **Firewall Rules**: Security configuration for all resources

## Features

- ✅ OpenVPN server with automatic setup and client configuration
- ✅ K3s cluster with configurable instance types (default: `g4s.kube.medium`)
- ✅ Configurable CNI plugins (Flannel, Cilium)
- ✅ Secure firewall rules for all services
- ✅ Remote state storage in Civo Object Store
- ✅ Modular architecture following Terraform best practices
- ✅ Automatic kubeconfig generation

## Prerequisites

Before you begin, ensure you have:

1. **Terraform** installed (version >= 1.0)
   ```bash
   terraform version
   ```

2. **Civo Account** with an API token
   - Sign up at [civo.com](https://www.civo.com/)
   - Generate API token from Dashboard → Settings → Security

3. **SSH Key Pair** for VM access
   ```bash
   ssh-keygen -t rsa -b 4096 -C "your-email@example.com"
   ```

## Quick Start

### 1. Clone and Configure

```bash
cd ~/Documents/civo-infrastructure-terraform
cp terraform.tfvars.example terraform.tfvars
```

### 2. Edit Configuration

Edit `terraform.tfvars` with your values:

```hcl
civo_token     = "your-civo-api-token"
civo_region    = "LON1"
ssh_public_key = "ssh-rsa AAAAB3... your-public-key"

# Optional: Customize these values
project_name         = "my-project"
environment          = "production"
k3s_instance_type    = "g4s.kube.medium"
k3s_num_target_nodes = 3
k3s_cni              = "cilium"
```

### 3. Initialize Terraform

```bash
terraform init
```

### 4. Plan and Apply

```bash
# Review the execution plan
terraform plan

# Apply the configuration
terraform apply
```

The deployment takes approximately 5-10 minutes.

## Configuration Variables

### Required Variables

| Variable | Description | Example |
|----------|-------------|---------|
| `civo_token` | Civo API token | `"abc123..."` |
| `ssh_public_key` | SSH public key for VM access | `"ssh-rsa AAAAB3..."` |

### Optional Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `civo_region` | `LON1` | Civo region (LON1, NYC1, FRA1, PHX1) |
| `project_name` | `civo-infra` | Project name for resource naming |
| `environment` | `dev` | Environment (dev, staging, prod) |
| `k3s_instance_type` | `g4s.kube.medium` | Instance type for K3s nodes |
| `k3s_num_target_nodes` | `3` | Number of worker nodes |
| `k3s_cni` | `cilium` | CNI plugin (flannel, cilium) |
| `k3s_cluster_type` | `k3s` | Cluster type (k3s, talos) |
| `openvpn_vm_size` | `g3.small` | OpenVPN VM instance size |
| `vpn_client_network` | `10.8.0.0/24` | VPN client network CIDR |

## Outputs

After successful deployment, you'll see:

```bash
terraform output
```

Key outputs:
- `openvpn_public_ip`: Public IP of the OpenVPN server
- `k3s_api_endpoint`: Kubernetes API endpoint
- `k3s_kubeconfig`: Kubernetes configuration (sensitive)
- `object_store_bucket_name`: Name of the state bucket

## Usage

### Accessing OpenVPN

1. **Retrieve the client configuration:**
   ```bash
   # SSH into the OpenVPN server
   ssh root@$(terraform output -raw openvpn_public_ip)
   
   # Copy the client configuration
   cat ~/client-configs/client1.ovpn
   ```

2. **Connect to VPN:**
   - Copy the `client1.ovpn` file to your local machine
   - Import it into your OpenVPN client
   - Connect to access private resources

### Accessing K3s Cluster

1. **Get kubeconfig:**
   ```bash
   # Save kubeconfig to file
   terraform output -raw k3s_kubeconfig > kubeconfig.yaml
   
   # Or use the automatically generated file
   export KUBECONFIG=$(pwd)/kubeconfig-k3s-cluster.yaml
   ```

2. **Verify cluster access:**
   ```bash
   kubectl get nodes
   kubectl get pods --all-namespaces
   ```

### Remote State Configuration

After the first successful deployment:

1. **Uncomment backend configuration** in `backend.tf`
2. **Update with your bucket details** from outputs
3. **Migrate state to remote backend:**
   ```bash
   terraform init -migrate-state
   ```

## Architecture

```
┌─────────────────────────────────────────────────────────┐
│                      Civo Cloud                         │
├─────────────────────────────────────────────────────────┤
│                                                         │
│  ┌──────────────┐         ┌─────────────────────┐     │
│  │   Firewall   │────────▶│   OpenVPN VM        │     │
│  │              │         │   (Ubuntu 22.04)    │     │
│  │  - SSH: 22   │         │   - VPN: 1194/UDP   │     │
│  │  - VPN: 1194 │         │   - Public IP       │     │
│  │  - HTTP: 80  │         └─────────────────────┘     │
│  │  - HTTPS:443 │                                      │
│  │  - K8s: 6443 │         ┌─────────────────────┐     │
│  └──────────────┘────────▶│   K3s Cluster       │     │
│                            │   - 3x Nodes        │     │
│                            │   - Cilium CNI      │     │
│  ┌──────────────┐         │   - API: 6443       │     │
│  │ Object Store │         └─────────────────────┘     │
│  │  (tfstate)   │                                      │
│  └──────────────┘                                      │
│                                                         │
└─────────────────────────────────────────────────────────┘
```

## Module Structure

```
.
├── main.tf                    # Root module orchestration
├── variables.tf               # Variable definitions
├── outputs.tf                 # Output definitions
├── providers.tf               # Provider configuration
├── backend.tf                 # Remote state backend
└── modules/
    ├── object-store/          # Object store for tfstate
    ├── firewall/              # Security rules
    ├── openvpn-vm/            # OpenVPN server
    │   └── user-data.sh       # Cloud-init script
    └── k3s-cluster/           # Kubernetes cluster
```

## Best Practices Implemented

- ✅ **Modular Design**: Reusable modules for each component
- ✅ **Variable Validation**: Input validation for critical variables
- ✅ **Sensitive Data Handling**: Proper marking of sensitive outputs
- ✅ **Remote State**: S3-compatible backend for state management
- ✅ **Tagging**: Consistent resource tagging
- ✅ **Security**: Minimal firewall rules, no default access
- ✅ **Documentation**: Comprehensive inline and README documentation

## Troubleshooting

### OpenVPN Issues

**Problem**: Cannot connect to VPN
```bash
# Check OpenVPN service status
ssh root@<openvpn-ip>
systemctl status openvpn@server

# Check logs
tail -f /var/log/openvpn/openvpn.log
```

### K3s Cluster Issues

**Problem**: Cannot access cluster
```bash
# Verify cluster status
terraform output k3s_cluster_id

# Check cluster in Civo dashboard
# Or use Civo CLI
civo kubernetes show <cluster-name>
```

### Terraform State Issues

**Problem**: State lock errors
```bash
# Force unlock (use with caution)
terraform force-unlock <lock-id>
```

## Cleanup

To destroy all resources:

```bash
terraform destroy
```

**Warning**: This will permanently delete all resources including the K3s cluster and OpenVPN server.

## Security Considerations

1. **SSH Access**: Restrict `allowed_ssh_cidr` to your IP range
2. **VPN Access**: Limit `allowed_openvpn_cidr` to known networks
3. **API Tokens**: Never commit `terraform.tfvars` to version control
4. **Client Certificates**: Store OpenVPN client configs securely
5. **Kubeconfig**: Protect kubeconfig files (chmod 600)

## Support

For issues with:
- **Terraform Provider**: [Civo Terraform Provider](https://github.com/civo/terraform-provider-civo)
- **Civo Platform**: [Civo Support](https://www.civo.com/support)
- **This Project**: Open an issue in the repository

## License

This project is provided as-is for educational and production use.

## Contributing

Contributions welcome! Please follow Terraform best practices and update documentation accordingly.
