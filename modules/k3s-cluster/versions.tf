terraform {
  required_providers {
    civo = {
      source  = "civo/civo"
      version = "~> 1.1.7"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.0"
    }
  }
}
