# Create credentials first
resource "civo_object_store_credential" "loki_credentials" {
  name = "${var.project_name}-${var.environment}-loki-creds"
}

# Create object store using the credentials
resource "civo_object_store" "loki_logs" {
  name        = "${var.project_name}-${var.environment}-${var.bucket_name}"
  max_size_gb = var.max_size_gb
  region      = var.region != "" ? var.region : null

  access_key_id = civo_object_store_credential.loki_credentials.access_key_id
}
