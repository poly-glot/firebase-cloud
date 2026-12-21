locals {
  visual_claude_box_zone = sort(keys(google_compute_instance.devbox))[0]

  visual_claude_data_members = {
    box     = google_service_account.devbox.email
    runtime = module.visual_claude_identity.runtime_sa_email
  }

  visual_claude_database_condition = {
    expression = "resource.name == \"projects/${var.project_id}/databases/visual-claude\""
    title      = "visual-claude database only"
  }

  visual_claude_region = "europe-west1"
}

resource "google_project_service" "visual_claude" {
  for_each = toset([
    "fcm.googleapis.com",
    "fcmregistrations.googleapis.com",
    "firebaseinstallations.googleapis.com",
    "firebasestorage.googleapis.com",
    "drive.googleapis.com",
    "picker.googleapis.com",
  ])

  disable_on_destroy = false
  project            = var.project_id
  service            = each.value
}

resource "google_apikeys_key" "visual_claude_picker" {
  provider     = google-beta
  project      = var.project_id
  name         = "visual-claude-picker"
  display_name = "visual-claude Drive Picker"

  restrictions {
    browser_key_restrictions {
      allowed_referrers = ["https://visual-claude-junaid.web.app/*"]
    }

    api_targets {
      service = "picker.googleapis.com"
    }
  }

  depends_on = [google_project_service.visual_claude]
}

module "visual_claude_identity" {
  source = "../modules/app-identity"

  app_name = "visual-claude"

  ci_cd_roles = [
    "roles/firebasehosting.admin",
    "roles/firebase.admin",
    "roles/run.admin",
    "roles/artifactregistry.writer",
    "roles/iam.serviceAccountUser",
    "roles/serviceusage.serviceUsageConsumer",
  ]

  github_org  = var.github_org
  github_repo = "visual-claude"
  project_id  = var.project_id

  runtime_roles = [
    "roles/logging.logWriter",
    "roles/monitoring.metricWriter",
    "roles/cloudtrace.agent",
  ]

  wif_pool_id   = var.wif_pool_id
  wif_pool_name = var.wif_pool_name
}

module "visual_claude_firestore" {
  source = "../modules/firestore-databases"

  database_name = "visual-claude"
  project_id    = var.project_id
  region        = local.visual_claude_region
}

module "visual_claude_hosting" {
  source = "../modules/hosting"

  project_id = var.project_id
  site_id    = "visual-claude-junaid"
}

resource "google_storage_bucket" "visual_claude_pictures" {
  force_destroy               = false
  labels                      = { app = "visual-claude" }
  location                    = local.visual_claude_region
  name                        = "${var.project_id}-visual-claude-pictures"
  project                     = var.project_id
  public_access_prevention    = "enforced"
  uniform_bucket_level_access = true
}

resource "google_firebase_storage_bucket" "visual_claude_pictures" {
  provider = google-beta

  bucket_id = google_storage_bucket.visual_claude_pictures.name
  project   = var.project_id

  depends_on = [google_project_service.visual_claude]
}

resource "google_storage_bucket_iam_member" "visual_claude_pictures" {
  for_each = local.visual_claude_data_members

  bucket = google_storage_bucket.visual_claude_pictures.name
  member = "serviceAccount:${each.value}"
  role   = "roles/storage.objectAdmin"
}

resource "google_project_iam_member" "visual_claude_database" {
  for_each = local.visual_claude_data_members

  member  = "serviceAccount:${each.value}"
  project = var.project_id
  role    = "roles/datastore.user"

  condition {
    expression = local.visual_claude_database_condition.expression
    title      = local.visual_claude_database_condition.title
  }
}

resource "google_project_iam_member" "visual_claude_box_messaging" {
  member  = "serviceAccount:${google_service_account.devbox.email}"
  project = var.project_id
  role    = "roles/firebasecloudmessaging.admin"
}

resource "google_project_iam_custom_role" "visual_claude_box_starter" {
  description = "Read and start one dev box instance"
  permissions = ["compute.instances.get", "compute.instances.start"]
  project     = var.project_id
  role_id     = "visualClaudeBoxStarter"
  title       = "visual-claude box starter"
}

resource "google_compute_instance_iam_member" "visual_claude_box_starter" {
  for_each = google_compute_instance.devbox

  instance_name = each.value.name
  member        = "serviceAccount:${module.visual_claude_identity.runtime_sa_email}"
  project       = var.project_id
  role          = google_project_iam_custom_role.visual_claude_box_starter.id
  zone          = each.value.zone
}

module "visual_claude_cloud_run" {
  source = "../modules/cloud-run"

  allow_unauthenticated = true

  env_vars = {
    BOX_SERVICE_ACCOUNT = google_service_account.devbox.email
    DEVBOX_INSTANCE     = google_compute_instance.devbox[local.visual_claude_box_zone].name
    DEVBOX_ZONE         = local.visual_claude_box_zone
    FIREBASE_PROJECT_ID = var.project_id
    FIRESTORE_DATABASE  = module.visual_claude_firestore.database_name
    OWNER_EMAIL         = var.visual_claude_owner_email
    OWNER_GOOGLE_ID     = var.visual_claude_owner_google_id
    PICTURES_BUCKET     = google_storage_bucket.visual_claude_pictures.name
    PUBLIC_RUN_URL      = "https://visual-claude-4peyon4phq-ew.a.run.app"
  }

  health_path           = "/api/health"
  max_instances         = 1
  min_instances         = 0
  project_id            = var.project_id
  region                = local.visual_claude_region
  request_timeout       = "3600s"
  service_account_email = module.visual_claude_identity.runtime_sa_email
  service_name          = "visual-claude"

  depends_on = [module.visual_claude_identity]
}

resource "google_cloud_run_v2_service_iam_member" "visual_claude_box_invoker" {
  location = local.visual_claude_region
  member   = "serviceAccount:${google_service_account.devbox.email}"
  name     = module.visual_claude_cloud_run.service_name
  project  = var.project_id
  role     = "roles/run.invoker"
}

resource "google_firebase_web_app" "visual_claude" {
  provider = google-beta

  display_name = "visual-claude"
  project      = var.project_id
}

data "google_firebase_web_app_config" "visual_claude" {
  provider = google-beta

  project    = var.project_id
  web_app_id = google_firebase_web_app.visual_claude.app_id
}

variable "visual_claude_owner_email" {
  description = "Google account email of the one person who may sign in to visual-claude"
  sensitive   = true
  type        = string

  validation {
    condition     = can(regex("^[A-Za-z0-9._+-]+@[A-Za-z0-9.-]+$", var.visual_claude_owner_email))
    error_message = "visual_claude_owner_email must be an email address; set the VISUAL_CLAUDE_OWNER_EMAIL GitHub secret."
  }
}

variable "visual_claude_owner_google_id" {
  description = "Google identity of that account, the identities.google.com value of its Firebase ID token"
  sensitive   = true
  type        = string

  validation {
    condition     = can(regex("^[0-9]+$", var.visual_claude_owner_google_id))
    error_message = "visual_claude_owner_google_id must be the numeric Google identity; set the VISUAL_CLAUDE_OWNER_GOOGLE_ID GitHub secret."
  }
}

output "visual_claude_wif_provider" {
  description = "WIF_PROVIDER for visual-claude repo GitHub secrets"
  value       = module.visual_claude_identity.wif_provider
}

output "visual_claude_gcp_sa_email" {
  description = "GCP_SA_EMAIL for visual-claude repo GitHub secrets"
  value       = module.visual_claude_identity.ci_cd_sa_email
}

output "visual_claude_cloud_run_url" {
  description = "Cloud Run URL for visual-claude"
  value       = module.visual_claude_cloud_run.service_url
}

output "visual_claude_pictures_bucket" {
  description = "Bucket holding visual-claude pictures"
  value       = google_storage_bucket.visual_claude_pictures.name
}

output "visual_claude_web_app_id" {
  description = "Firebase web app id for visual-claude"
  value       = google_firebase_web_app.visual_claude.app_id
}

output "visual_claude_web_config" {
  description = "Firebase web config for the visual-claude build, to copy into GitHub variables"
  value = {
    apiKey            = data.google_firebase_web_app_config.visual_claude.api_key
    appId             = google_firebase_web_app.visual_claude.app_id
    authDomain        = data.google_firebase_web_app_config.visual_claude.auth_domain
    messagingSenderId = data.google_firebase_web_app_config.visual_claude.messaging_sender_id
    projectId         = var.project_id
  }
}
