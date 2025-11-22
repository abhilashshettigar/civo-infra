# WARP.md

This file provides guidance to WARP (warp.dev) when working with code in this repository.

## Repository Overview

This is a Terraform project that provisions a complete infrastructure on Civo Cloud, including an OpenVPN VM, a K3s Kubernetes cluster, object storage for Terraform state, and firewall rules. The project follows a modular architecture with reusable components.

## Architecture

### Module Structure
The codebase is organized into self-contained modules under `modules/`:
- **object-store**: Creates S3-compatible object storage for Terraform state
- **firewall**: Manages security rules for SSH (22), OpenVPN (1194/UDP), HTTP (80), HTTPS (443), and K8s API (6443)
- **openvpn-vm**: Provisions an Ubuntu 22.04 VM with OpenVPN configured via cloud-init (`user-data.sh`)
- **k3s-cluster**: Creates a managed K3s Kubernetes cluster with configurable CNI (Flannel or Cilium)

### Root Configuration
- `main.tf`: Orchestrates all modules with proper dependency management (firewall → VMs/cluster)
- `variables.tf`: Defines all input variables with validation (CNI and cluster_type constraints)
- `outputs.tf`: Exposes critical outputs (IPs, kubeconfig, bucket details)
- `backend.tf`: Remote state configuration (must be enabled after initial deployment)
- `providers.tf`: Civo provider configuration (requires token and region)

### Key Dependencies
- Modules depend on `firewall_id` from the firewall module
- OpenVPN VM uses templated `user-data.sh` with VPN network CIDR calculations
- K3s cluster automatically generates kubeconfig and saves to `kubeconfig-{cluster_name}.yaml`

## Common Commands

### Initial Setup
```bash
# Copy example configuration
cp terraform.tfvars.example terraform.tfvars

# Edit terraform.tfvars with your Civo token and SSH key
# NEVER commit terraform.tfvars to version control

# Initialize Terraform (download providers)
terraform init
```

### Development Workflow
```bash
# Format all Terraform files
terraform fmt -recursive

# Validate configuration
terraform validate

# Review execution plan
terraform plan

# Apply changes (will prompt for confirmation)
terraform apply

# Apply without confirmation (use with caution)
terraform apply -auto-approve
```

### Working with Outputs
```bash
# List all outputs
terraform output

# Get specific output value
terraform output openvpn_public_ip
terraform output k3s_api_endpoint

# Get sensitive output (kubeconfig)
terraform output -raw k3s_kubeconfig > kubeconfig.yaml

# Use the auto-generated kubeconfig
export KUBECONFIG=$(pwd)/kubeconfig-k3s-cluster.yaml
kubectl get nodes
```

### Module Development
```bash
# Format a specific module
terraform fmt modules/openvpn-vm/

# Validate after module changes
terraform validate

# Plan targeting a specific module
terraform plan -target=module.openvpn_vm
terraform plan -target=module.k3s_cluster

# Apply targeting a specific module (for testing)
terraform apply -target=module.firewall
```

### State Management
```bash
# After first deployment, enable remote state:
# 1. Get bucket name from outputs
terraform output object_store_bucket_name

# 2. Uncomment backend configuration in backend.tf
# 3. Update bucket name and endpoint in backend.tf

# 4. Migrate state to remote backend
terraform init -migrate-state

# List resources in state
terraform state list

# Show specific resource details
terraform state show module.openvpn_vm.civo_instance.openvpn

# Force unlock state (use with extreme caution)
terraform force-unlock <lock-id>
```

### Cleanup
```bash
# Destroy all resources (requires confirmation)
terraform destroy

# Destroy specific resource
terraform destroy -target=module.k3s_cluster

# Review destroy plan first
terraform plan -destroy
```

## Configuration Guidelines

### Variable Validation
When modifying `variables.tf`:
- CNI must be either "flannel" or "cilium" (validated)
- Cluster type must be either "k3s" or "talos" (validated)
- Always mark sensitive variables (like `civo_token`) with `sensitive = true`

### Sensitive Data Handling
- Never commit `terraform.tfvars` (already in `.gitignore`)
- Kubeconfig files (`kubeconfig*.yaml`) are excluded from git
- OpenVPN client configs (`*.ovpn`) are excluded from git
- Mark sensitive outputs with `sensitive = true` in `outputs.tf`

### Module Dependencies
When modifying modules, respect these dependencies:
1. Firewall module must be created first
2. OpenVPN VM and K3s cluster depend on `firewall_id`
3. Backend configuration requires object store to exist first

### Civo-Specific Considerations
- Available regions: LON1, NYC1, FRA1, PHX1
- Default K3s instance type: `g4s.kube.medium`
- Default OpenVPN VM size: `g3.small`
- Object store endpoint format: `https://objectstore.{region}.civo.com`

## Troubleshooting

### OpenVPN VM Issues
```bash
# SSH into OpenVPN VM
ssh root@$(terraform output -raw openvpn_public_ip)

# Check OpenVPN service status on VM
systemctl status openvpn@server

# View OpenVPN logs
tail -f /var/log/openvpn/openvpn.log

# Retrieve client configuration
cat ~/client-configs/client1.ovpn
```

### K3s Cluster Issues
```bash
# Verify cluster exists in Civo
terraform output k3s_cluster_id

# Re-download kubeconfig
terraform output -raw k3s_kubeconfig > kubeconfig.yaml
chmod 600 kubeconfig.yaml

# Use Civo CLI to check cluster (if installed)
civo kubernetes show $(terraform output -raw k3s_cluster_name)
```

### Common Terraform Errors
- **State lock errors**: Another process is running; wait or use `terraform force-unlock`
- **Provider authentication**: Verify `civo_token` in `terraform.tfvars`
- **Resource quota**: Check Civo account limits for VMs/clusters
- **Firewall dependency**: If firewall changes, may need to recreate dependent resources

## Security Best Practices

### Firewall Configuration
- Default configuration allows `0.0.0.0/0` for SSH and OpenVPN
- **Production**: Restrict `allowed_ssh_cidr` and `allowed_openvpn_cidr` to known IP ranges
- K8s API (6443) is open by default; consider VPN-only access for production

### Secrets Management
- Store `terraform.tfvars` securely (encrypted at rest, never in version control)
- Protect kubeconfig files: `chmod 600 kubeconfig*.yaml`
- Rotate SSH keys periodically
- Use different API tokens for different environments

### State File Security
- State files contain sensitive data (kubeconfig, IPs)
- Remote backend (S3) is recommended over local state
- Enable versioning on object store bucket for state recovery
- Consider state file encryption for production

## Workflow Notes

### Two-Stage Deployment
The project requires a two-stage process due to remote state bootstrap:
1. **Stage 1**: Deploy with local state (creates object store)
2. **Stage 2**: Enable remote backend in `backend.tf` and migrate state

### Generated Files
The following files are auto-generated and git-ignored:
- `.terraform/` directory (provider plugins)
- `*.tfstate` and `*.tfstate.*` (state files)
- `kubeconfig-{cluster_name}.yaml` (K8s access)
- `.terraform.lock.hcl` (provider versions - optionally committed)

### Module Templating
The `openvpn-vm` module uses `templatefile()` to inject variables into `user-data.sh`:
- `VPN_CLIENT_NETWORK_BASE`: Extracted from CIDR (e.g., "10.8.0.0")
- `VPN_CLIENT_NETWORK_MASK`: Calculated netmask (e.g., "255.255.255.0")
- `VPN_CLIENT_NETWORK_CIDR`: Full CIDR notation (e.g., "10.8.0.0/24")

When modifying OpenVPN configuration, ensure these variables are used correctly in the user-data script.
