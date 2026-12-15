variable "project_id" {
  description = "GCP project ID"
  type        = string
}

variable "region" {
  description = "GCP region"
  type        = string
}

variable "authorized_domains" {
  description = "Domains allowed to complete Firebase Auth sign-in; null leaves the list unmanaged"
  type        = list(string)
  default     = null
}
