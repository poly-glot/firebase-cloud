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
