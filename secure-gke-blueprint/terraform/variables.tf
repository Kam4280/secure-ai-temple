variable "gcp_project_id" {
  type        = string
  description = "The target Google Cloud Project ID for secure resource allocation"
}

variable "gcp_region" {
  type        = string
  default     = "us-central1"
  description = "The target GCP region for all isolated infrastructure resources"
}
