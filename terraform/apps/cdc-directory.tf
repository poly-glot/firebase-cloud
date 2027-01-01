module "cdc_directory_identity" {
  source = "../modules/app-identity"

  project_id    = var.project_id
  app_name      = "cdc-directory"
  github_org    = var.github_org
  github_repo   = "zig-cdc-directory"
  wif_pool_id   = var.wif_pool_id
  wif_pool_name = var.wif_pool_name

  runtime_roles = [
    "roles/logging.logWriter",
    "roles/monitoring.metricWriter",
  ]
}

module "cdc_directory_db" {
  source = "../modules/app-with-mysql"

  project_id       = var.project_id
  app_name         = "cdc-directory"
  database_name    = "directory"
  runtime_sa_email = module.cdc_directory_identity.runtime_sa_email
}

locals {
  cdc_directory_secrets = {
    ELASTICSEARCH_API_KEY = google_secret_manager_secret.cdc_directory_es_api_key.secret_id
    KUBERNETES_TOKEN      = google_secret_manager_secret.cdc_directory_kubernetes_token.secret_id
    MYSQL_HOST            = "db-host"
    MYSQL_PASSWORD        = "cdc-directory-db-pass"
    MYSQL_USER            = "cdc-directory-db-user"
  }

  cdc_directory_env = {
    DEMO_REBUILD_INTERVAL                      = "PT1H"
    DEMO_RESET_AFTER                           = "PT1H"
    DOCKER_URL                                 = ""
    ELASTICSEARCH_URL                          = "https://elasticsearch.junaid.guru"
    KUBERNETES_CA                              = file("${path.module}/oke-ca.pem")
    KUBERNETES_URL                             = "https://141.147.109.90:6443"
    MYSQL_PORT                                 = "3306"
    SPRING_DATASOURCE_HIKARI_MAXIMUM_POOL_SIZE = "5"
    SPRING_DATASOURCE_HIKARI_MAX_LIFETIME      = "300000"
  }
}

resource "google_secret_manager_secret" "cdc_directory_es_api_key" {
  project   = var.project_id
  secret_id = "cdc-directory-es-api-key"
  replication {
    auto {}
  }
}

resource "google_secret_manager_secret_iam_member" "cdc_directory_es_api_key_read" {
  member    = "serviceAccount:${module.cdc_directory_identity.runtime_sa_email}"
  project   = var.project_id
  role      = "roles/secretmanager.secretAccessor"
  secret_id = google_secret_manager_secret.cdc_directory_es_api_key.secret_id
}

resource "google_secret_manager_secret" "cdc_directory_kubernetes_token" {
  project   = var.project_id
  secret_id = "cdc-directory-kubernetes-token"
  replication {
    auto {}
  }
}

resource "google_secret_manager_secret_iam_member" "cdc_directory_kubernetes_token_read" {
  member    = "serviceAccount:${module.cdc_directory_identity.runtime_sa_email}"
  project   = var.project_id
  role      = "roles/secretmanager.secretAccessor"
  secret_id = google_secret_manager_secret.cdc_directory_kubernetes_token.secret_id
}

module "cdc_directory_hosting" {
  source = "../modules/hosting"

  project_id = var.project_id
  site_id    = "cdc-directory"
}

resource "google_firebase_hosting_custom_domain" "cdc_directory" {
  provider      = google-beta
  project       = var.project_id
  site_id       = module.cdc_directory_hosting.site_id
  custom_domain = "cdc.junaid.guru"

  wait_dns_verification = false
}

module "cdc_directory_cloud_run" {
  source = "../modules/cloud-run"

  project_id            = var.project_id
  region                = var.region
  service_name          = "cdc-directory"
  service_account_email = module.cdc_directory_identity.runtime_sa_email
  memory                = "2Gi"
  max_instances         = 1
  health_path           = "/css/tokens.css"
  env_vars              = local.cdc_directory_env
  secret_env_vars       = local.cdc_directory_secrets

  startup_probe = {
    initial_delay_seconds = 5
    period_seconds        = 10
    failure_threshold     = 12
    timeout_seconds       = 3
  }

  depends_on = [
    module.cdc_directory_db,
    google_secret_manager_secret_iam_member.cdc_directory_es_api_key_read,
    google_secret_manager_secret_iam_member.cdc_directory_kubernetes_token_read,
  ]
}
