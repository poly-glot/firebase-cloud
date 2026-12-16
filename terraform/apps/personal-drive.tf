locals {
  personal_drive_domain  = "drive.junaid.guru"
  personal_drive_site_id = "personal-drive-junaid"
}

module "personal_drive_identity" {
  source = "../modules/app-identity"

  app_name      = "personal-drive"
  github_org    = var.github_org
  github_repo   = "personal-drive"
  project_id    = var.project_id
  wif_pool_id   = var.wif_pool_id
  wif_pool_name = var.wif_pool_name

  ci_cd_roles = [
    "roles/artifactregistry.writer",
    "roles/firebase.admin",
    "roles/firebasehosting.admin",
    "roles/iam.serviceAccountUser",
    "roles/run.admin",
    "roles/serviceusage.serviceUsageConsumer",
  ]

  runtime_roles = [
    "roles/cloudtrace.agent",
    "roles/logging.logWriter",
    "roles/monitoring.metricWriter",
  ]
}

module "personal_drive_hosting" {
  source = "../modules/hosting"

  project_id = var.project_id
  site_id    = local.personal_drive_site_id
}

resource "google_firebase_hosting_custom_domain" "personal_drive" {
  custom_domain         = local.personal_drive_domain
  project               = var.project_id
  provider              = google-beta
  site_id               = module.personal_drive_hosting.site_id
  wait_dns_verification = false
}

resource "google_firebase_web_app" "personal_drive" {
  deletion_policy = "DELETE"
  display_name    = "personal-drive"
  project         = var.project_id
  provider        = google-beta
}

data "google_firebase_web_app_config" "personal_drive" {
  project    = var.project_id
  provider   = google-beta
  web_app_id = google_firebase_web_app.personal_drive.app_id
}

resource "google_storage_bucket" "personal_drive" {
  location                    = var.region
  name                        = "${var.project_id}-personal-drive"
  project                     = var.project_id
  public_access_prevention    = "enforced"
  storage_class               = "STANDARD"
  uniform_bucket_level_access = true

  cors {
    max_age_seconds = 3600
    method          = ["PUT"]
    origin          = ["https://${local.personal_drive_domain}", "https://${local.personal_drive_site_id}.web.app"]
    response_header = ["Content-Range", "Content-Type", "Range", "X-Goog-Upload-Status"]
  }

  lifecycle_rule {
    action {
      type = "Delete"
    }
    condition {
      age            = 7
      matches_prefix = [".archive/"]
    }
  }

  lifecycle_rule {
    action {
      type = "Delete"
    }
    condition {
      age            = 8
      matches_prefix = [".links/"]
    }
  }

  soft_delete_policy {
    retention_duration_seconds = 0
  }
}

resource "google_storage_bucket_iam_member" "personal_drive_runtime_objects" {
  bucket = google_storage_bucket.personal_drive.name
  member = "serviceAccount:${module.personal_drive_identity.runtime_sa_email}"
  role   = "roles/storage.objectAdmin"
}

module "personal_drive_cloud_run" {
  source = "../modules/cloud-run"

  max_instances         = 2
  memory                = "512Mi"
  project_id            = var.project_id
  region                = var.region
  request_timeout       = "3600s"
  service_account_email = module.personal_drive_identity.runtime_sa_email
  service_name          = "personal-drive"

  env_vars = {
    ALLOWED_EMAIL        = "junaidart@gmail.com"
    ALLOWED_GOOGLE_ID    = "116939459775334600112"
    BUCKET               = google_storage_bucket.personal_drive.name
    FIREBASE_API_KEY     = data.google_firebase_web_app_config.personal_drive.api_key
    FIREBASE_AUTH_DOMAIN = data.google_firebase_web_app_config.personal_drive.auth_domain
    FIREBASE_PROJECT_ID  = var.project_id
  }

  depends_on = [module.personal_drive_identity]
}
