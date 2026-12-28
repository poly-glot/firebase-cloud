variable "project_id" {
  description = "GCP project ID"
  type        = string
}

variable "region" {
  description = "GCP region"
  type        = string
}

variable "service_name" {
  description = "Cloud Run service name"
  type        = string
}

variable "image" {
  description = "Container image (updated by CI/CD after initial deploy)"
  type        = string
  default     = "us-docker.pkg.dev/cloudrun/container/hello"
}

variable "service_account_email" {
  description = "Runtime service account email"
  type        = string
}

variable "min_instances" {
  type    = number
  default = 0
}

variable "max_instances" {
  type    = number
  default = 10
}

variable "cpu" {
  type    = string
  default = "1"
}

variable "cpu_idle" {
  description = "Throttle CPU outside requests. False keeps CPU allocated for background work, billed for the instance's whole life."
  type        = bool
  default     = true
}

variable "memory" {
  type    = string
  default = "512Mi"
}

variable "env_vars" {
  type    = map(string)
  default = {}
}

variable "secret_env_vars" {
  description = "Environment variables sourced from Secret Manager: env name => secret_id (latest version)"
  type        = map(string)
  default     = {}
}

variable "session_affinity" {
  description = "Route a client's requests to the same instance (for in-memory sessions)"
  type        = bool
  default     = false
}

variable "health_path" {
  description = "HTTP path for startup/liveness probes"
  type        = string
  default     = "/api/health"
}

variable "probe_headers" {
  description = "Headers sent with the startup and liveness probes, for an app that answers only to its own host name"
  type        = map(string)
  default     = {}
}

variable "startup_probe" {
  description = "Startup-probe schedule. Defaults preserve the original behaviour; override per-app to tune cold-start readiness."
  type = object({
    initial_delay_seconds = number
    period_seconds        = number
    failure_threshold     = number
    timeout_seconds       = number
  })
  default = {
    initial_delay_seconds = 5
    period_seconds        = 10
    failure_threshold     = 3
    timeout_seconds       = 3
  }
}

variable "allow_unauthenticated" {
  description = "Allow public access to the service"
  type        = bool
  default     = true
}

variable "request_timeout" {
  description = "Longest time one request may run, such as a large streamed download"
  type        = string
  default     = "300s"
}

variable "max_request_concurrency" {
  description = "Requests one instance takes at once. Null keeps the Cloud Run default."
  type        = number
  default     = null
}
