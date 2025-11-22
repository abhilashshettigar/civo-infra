output "bucket_name" {
  description = "Name of the Loki logs bucket"
  value       = civo_object_store.loki_logs.name
}

output "bucket_url" {
  description = "URL of the Loki logs bucket"
  value       = civo_object_store.loki_logs.bucket_url
}

output "access_key_id" {
  description = "Access key ID for the Loki bucket"
  value       = civo_object_store_credential.loki_credentials.access_key_id
  sensitive   = true
}

# Note: secret_access_key is not exposed by the Terraform provider after creation
# You must retrieve it using: civo objectstore credential secret --access-key=<ACCESS_KEY_ID>

output "endpoint" {
  description = "Endpoint URL for the Loki bucket"
  value       = "https://objectstore.${civo_object_store.loki_logs.region}.civo.com"
}
