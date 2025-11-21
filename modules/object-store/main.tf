resource "civo_object_store" "terraform_state" {
  name        = "${var.project_name}-${var.environment}-${var.bucket_name}"
  max_size_gb = var.max_size_gb
  region      = var.region

  access_key_id = var.access_key_id != "" ? var.access_key_id : null
}

resource "civo_object_store_credential" "state_credentials" {
  name              = "${var.project_name}-${var.environment}-state-creds"
  access_key_id     = civo_object_store.terraform_state.access_key_id
  secret_access_key = civo_object_store.terraform_state.secret_access_key
}
