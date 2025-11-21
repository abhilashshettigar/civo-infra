variable "bucket_name" {
  description = "Name of the object store bucket"
  type        = string
}

variable "project_name" {
  description = "Project name for resource naming"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "max_size_gb" {
  description = "Maximum size of the object store in GB"
  type        = number
  default     = 500
}

variable "region" {
  description = "Region for the object store"
  type        = string
  default     = ""
}

variable "access_key_id" {
  description = "Optional access key ID for the object store"
  type        = string
  default     = ""
}
