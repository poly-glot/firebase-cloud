resource "google_service_account" "cdc_directory_runtime" {
  project      = var.project_id
  account_id   = "cdc-directory-runtime"
  display_name = "cdc-directory Cloud Run Runtime"
  description  = "Runtime identity for cdc-directory on Cloud Run"
}

moved {
  from = module.cdc_directory_identity.google_service_account.runtime
  to   = google_service_account.cdc_directory_runtime
}

module "cdc_directory_db" {
  source = "../modules/app-with-mysql"

  project_id       = var.project_id
  app_name         = "cdc-directory"
  database_name    = "directory"
  runtime_sa_email = google_service_account.cdc_directory_runtime.email
}

resource "google_secret_manager_secret" "cdc_directory_es_api_key" {
  project   = var.project_id
  secret_id = "cdc-directory-es-api-key"
  replication {
    auto {}
  }
}
