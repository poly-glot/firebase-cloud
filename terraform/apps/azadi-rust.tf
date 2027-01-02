module "azadi_rust_identity" {
  source = "../modules/app-identity"

  project_id    = var.project_id
  app_name      = "azadi-rust"
  github_org    = var.github_org
  github_repo   = "azadi-rust"
  wif_pool_id   = var.wif_pool_id
  wif_pool_name = var.wif_pool_name

  runtime_roles = [
    "roles/logging.logWriter",
    "roles/monitoring.metricWriter",
  ]
}

module "azadi_rust_hosting" {
  source = "../modules/hosting"

  project_id = var.project_id
  site_id    = "azadi-rust"
}

resource "google_firebase_hosting_custom_domain" "azadi_rust" {
  provider      = google-beta
  project       = var.project_id
  site_id       = module.azadi_rust_hosting.site_id
  custom_domain = local.azadi_rust_domain

  wait_dns_verification = false
}

module "azadi_rust_db" {
  source = "../modules/app-with-mysql"

  project_id       = var.project_id
  app_name         = "azadi-rust"
  database_name    = "azadi_rust"
  runtime_sa_email = module.azadi_rust_identity.runtime_sa_email
}

locals {
  azadi_rust_secrets = {
    APP_KEY      = "azadi-rust-app-key"
    DATABASE_URL = "azadi-rust-database-url"
  }

  azadi_rust_domain = "azadi-rust.junaid.guru"

  azadi_rust_env = {
    APP_NAME           = "Azadi Financial Services"
    APP_URL            = "https://${local.azadi_rust_domain}"
    DB_MAX_CONNECTIONS = "5"
    DEMO_LOGIN         = "true"
    LOG_LEVEL          = "info"
    MAIL_FROM_ADDRESS  = "noreply@azadi.example"
    SESSION_ENCRYPT    = "true"
    TRUSTED_PROXIES    = "2"
  }
}

resource "google_secret_manager_secret" "azadi_rust" {
  for_each = local.azadi_rust_secrets

  project   = var.project_id
  secret_id = each.value
  replication {
    auto {}
  }
}

resource "google_secret_manager_secret_iam_member" "azadi_rust_runtime_read" {
  for_each = google_secret_manager_secret.azadi_rust

  member    = "serviceAccount:${module.azadi_rust_identity.runtime_sa_email}"
  project   = var.project_id
  role      = "roles/secretmanager.secretAccessor"
  secret_id = each.value.secret_id
}

module "azadi_rust_cloud_run" {
  source = "../modules/cloud-run"

  project_id            = var.project_id
  region                = var.region
  service_name          = "azadi-rust-api"
  service_account_email = module.azadi_rust_identity.runtime_sa_email
  memory                = "512Mi"
  max_instances         = 1
  health_path           = "/health"
  probe_headers         = { X-Forwarded-Host = local.azadi_rust_domain }
  env_vars              = local.azadi_rust_env
  secret_env_vars       = local.azadi_rust_secrets

  startup_probe = {
    failure_threshold     = 30
    initial_delay_seconds = 0
    period_seconds        = 1
    timeout_seconds       = 1
  }

  depends_on = [google_secret_manager_secret_iam_member.azadi_rust_runtime_read]
}

resource "google_cloud_run_v2_job" "azadi_rust_migrate" {
  provider = google-beta
  project  = var.project_id
  name     = "azadi-rust-api-migrate"
  location = var.region

  deletion_protection = false

  template {
    template {
      service_account = module.azadi_rust_identity.runtime_sa_email
      max_retries     = 0
      timeout         = "300s"

      containers {
        image = "us-docker.pkg.dev/cloudrun/container/hello"
        args  = ["migrate", "--force", "--seed"]

        dynamic "env" {
          for_each = local.azadi_rust_env
          content {
            name  = env.key
            value = env.value
          }
        }

        dynamic "env" {
          for_each = local.azadi_rust_secrets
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

        resources {
          limits = {
            cpu    = "1"
            memory = "512Mi"
          }
        }
      }
    }
  }

  lifecycle {
    ignore_changes = [template[0].template[0].containers[0].image]
  }

  depends_on = [google_secret_manager_secret_iam_member.azadi_rust_runtime_read]
}

resource "google_cloud_run_v2_service_iam_member" "azadi_rust_ci_deploy" {
  location = var.region
  member   = "serviceAccount:${module.azadi_rust_identity.ci_cd_sa_email}"
  name     = module.azadi_rust_cloud_run.service_name
  project  = var.project_id
  role     = "roles/run.developer"
}

resource "google_cloud_run_v2_job_iam_member" "azadi_rust_ci_deploy" {
  location = var.region
  member   = "serviceAccount:${module.azadi_rust_identity.ci_cd_sa_email}"
  name     = google_cloud_run_v2_job.azadi_rust_migrate.name
  project  = var.project_id
  role     = "roles/run.developer"
}
