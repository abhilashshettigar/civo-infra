# terraform {
#   backend "s3" {
#     endpoints = {
#       s3 = "https://objectstore.mum1.civo.com"
#     }
#     bucket                      = "civoo-tfstate"
#     key                         = "terraform.tfstate"
#     region                      = "us-east-1"
#     skip_region_validation      = true
#     skip_credentials_validation = true
#     skip_metadata_api_check     = true
#     use_path_style            = true
#   }
# }
