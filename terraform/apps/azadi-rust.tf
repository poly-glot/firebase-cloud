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
  custom_domain = "azadi-rust.junaid.guru"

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
