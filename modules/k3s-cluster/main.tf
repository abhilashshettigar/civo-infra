resource "civo_kubernetes_cluster" "k3s" {
  name        = "${var.project_name}-${var.environment}-${var.cluster_name}"
  firewall_id = var.firewall_id

  cluster_type = var.cluster_type
  cni          = var.cni
  kubernetes_version = "latest"
  pools {
    size       = var.instance_type
    node_count = var.num_target_nodes
  }

  tags = "k3s kubernetes ${var.environment} ${var.project_name}"
}

# Save kubeconfig to local file (optional)
resource "local_file" "kubeconfig" {
  filename = "${civo_kubernetes_cluster.k3s.name}-kubeconfig"  # Define the path and file name
  content  = civo_kubernetes_cluster.k3s.kubeconfig
}
