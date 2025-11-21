output "bucket_name" {
  description = "Name of the object store bucket"
  value       = civo_object_store.terraform_state.name
}

output "bucket_url" {
  description = "URL of the object store bucket"
  value       = civo_object_store.terraform_state.bucket_url
}

output "access_key_id" {
  description = "Access key ID for the object store"
  value       = civo_object_store.terraform_state.access_key_id
  sensitive   = true
}

output "secret_access_key" {
  description = "Secret access key for the object store"
  value       = civo_object_store.terraform_state.secret_access_key
  sensitive   = true
}

output "endpoint" {
  description = "Endpoint URL for the object store"
  value       = "https://objectstore.${civo_object_store.terraform_state.region}.civo.com"
}
