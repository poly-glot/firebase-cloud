# ─────────────────────────────────────────────────────────────
# Cloud Run Service (per-app)
# ─────────────────────────────────────────────────────────────

resource "google_cloud_run_v2_service" "default" {
  provider = google-beta
  project  = var.project_id
  name     = var.service_name
  location = var.region

  deletion_protection = false

  scaling {
    manual_instance_count = 0
    min_instance_count    = 0
  }

  template {
    max_instance_request_concurrency = var.max_request_concurrency
    service_account                  = var.service_account_email
    session_affinity                 = var.session_affinity

    scaling {
      min_instance_count = var.min_instances
      max_instance_count = var.max_instances
    }

    containers {
      image = var.image

      resources {
        limits = {
          cpu    = var.cpu
          memory = var.memory
        }
        cpu_idle          = var.cpu_idle
        startup_cpu_boost = true
      }

      dynamic "env" {
        for_each = var.env_vars
        content {
          name  = env.key
          value = env.value
        }
      }

      dynamic "env" {
        for_each = var.secret_env_vars
        content {
          name = env.key
          value_source {
            secret_key_ref {
              secret  = env.value
              version = "latest"
            }
          }
        }
      }

      startup_probe {
        http_get {
          path = var.health_path

          dynamic "http_headers" {
            for_each = var.probe_headers
            content {
              name  = http_headers.key
              value = http_headers.value
            }
          }
        }
        initial_delay_seconds = var.startup_probe.initial_delay_seconds
        period_seconds        = var.startup_probe.period_seconds
        failure_threshold     = var.startup_probe.failure_threshold
        timeout_seconds       = var.startup_probe.timeout_seconds
      }

      liveness_probe {
        http_get {
          path = var.health_path

          dynamic "http_headers" {
            for_each = var.probe_headers
            content {
              name  = http_headers.key
              value = http_headers.value
            }
          }
        }
        period_seconds    = 30
        failure_threshold = 3
        timeout_seconds   = 3
      }
    }

    timeout               = var.request_timeout
    execution_environment = "EXECUTION_ENVIRONMENT_GEN2"
  }

  traffic {
    type    = "TRAFFIC_TARGET_ALLOCATION_TYPE_LATEST"
    percent = 100
  }

  lifecycle {
    ignore_changes = [
      template[0].containers[0].args,
      template[0].containers[0].image,
      traffic,
    ]
  }
}

resource "google_cloud_run_v2_service_iam_member" "public" {
  count    = var.allow_unauthenticated ? 1 : 0
  project  = var.project_id
  location = var.region
  name     = google_cloud_run_v2_service.default.name
  role     = "roles/run.invoker"
  member   = "allUsers"
}
