module "pxml_identity" {
  source = "../modules/app-identity"

  project_id    = var.project_id
  app_name      = "pxml"
  github_org    = var.github_org
  github_repo   = "pxml-website"
  wif_pool_id   = var.wif_pool_id
  wif_pool_name = var.wif_pool_name

  runtime_roles = [
    "roles/logging.logWriter",
    "roles/monitoring.metricWriter",
  ]
}

module "pxml_hosting" {
  source = "../modules/hosting"

  project_id = var.project_id
  site_id    = "pxml-junaid"
}

module "pxml_cloud_run" {
  source = "../modules/cloud-run"

  project_id            = var.project_id
  region                = var.region
  service_name          = "pxml-playground"
  service_account_email = module.pxml_identity.runtime_sa_email
  cpu                   = "2"
  memory                = "4Gi"
  max_instances         = 1
  health_path           = "/healthz"

  depends_on = [module.pxml_identity]
}

resource "google_firebase_hosting_custom_domain" "pxml" {
  provider      = google-beta
  project       = var.project_id
  site_id       = module.pxml_hosting.site_id
  custom_domain = "pxml.junaid.guru"

  wait_dns_verification = false
}
