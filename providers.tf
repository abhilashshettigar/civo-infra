terraform {
  # required_version = ">= 1.0"
  required_providers {
    civo = {
      source  = "civo/civo"
      version = "~> 1.1.7"
    }
  }
}

provider "civo" {
  # token  = var.civo_token
  region           = var.civo_region
  credentials_file = "~/.civo.json"
}
