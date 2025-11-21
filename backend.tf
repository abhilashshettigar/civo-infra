# Backend configuration for storing Terraform state in Civo Object Store
# 
# Note: This backend configuration should be uncommented and configured
# AFTER the object store bucket has been created in the first run.
#
# Steps to enable remote state:
# 1. Run terraform apply without this backend (local state)
# 2. Create the object store bucket
# 3. Uncomment the backend configuration below
# 4. Update with your bucket details
# 5. Run `terraform init -migrate-state` to move state to remote backend

# terraform {
#   backend "s3" {
#     bucket                      = "terraform-state-bucket"
#     key                         = "terraform.tfstate"
#     region                      = "LON1"
#     endpoint                    = "https://objectstore.lon1.civo.com"
#     skip_credentials_validation = true
#     skip_metadata_api_check     = true
#     skip_region_validation      = true
#     force_path_style            = true
#   }
# }
