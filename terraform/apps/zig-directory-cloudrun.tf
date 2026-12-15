# ─────────────────────────────────────────────────────────────
# zig-directory on Cloud Run
# ─────────────────────────────────────────────────────────────
# The web directory at directory.junaid.guru, rebuilt so nothing
# runs between visits. A Deno front is public; the Zig reader and
# search services take calls only from the front's service
# account. The snapshot files live in a private bucket.
# ─────────────────────────────────────────────────────────────

locals {
  zig_directory_startup_probe = {
    failure_threshold     = 30
    initial_delay_seconds = 0
    period_seconds        = 1
    timeout_seconds       = 1
  }
}

module "zig_directory_identity" {
  source = "../modules/app-identity"

  project_id    = var.project_id
  app_name      = "zig-directory"
  github_org    = var.github_org
  github_repo   = "zig-directory-cloudrun"
  wif_pool_id   = var.wif_pool_id
  wif_pool_name = var.wif_pool_name

  runtime_roles = [
    "roles/cloudtrace.agent",
    "roles/logging.logWriter",
    "roles/monitoring.metricWriter",
  ]
}

module "zig_directory_firestore" {
  source = "../modules/firestore-databases"

  project_id    = var.project_id
  region        = var.region
  database_name = "zig-directory"
}

module "zig_directory_hosting" {
  source = "../modules/hosting"

  project_id = var.project_id
  site_id    = "zig-directory"
}

resource "google_storage_bucket" "zig_directory_snapshots" {
  project                     = var.project_id
  name                        = "${var.project_id}-zig-directory-snapshots"
  location                    = var.region
  uniform_bucket_level_access = true
  force_destroy               = false
}

resource "google_storage_bucket_iam_member" "zig_directory_snapshots_runtime_viewer" {
  bucket = google_storage_bucket.zig_directory_snapshots.name
  role   = "roles/storage.objectViewer"
  member = "serviceAccount:${module.zig_directory_identity.runtime_sa_email}"
}

resource "google_storage_bucket_iam_member" "zig_directory_snapshots_ci_admin" {
  bucket = google_storage_bucket.zig_directory_snapshots.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${module.zig_directory_identity.ci_cd_sa_email}"
}

module "zig_directory_reader" {
  source = "../modules/cloud-run"

  project_id              = var.project_id
  region                  = var.region
  service_name            = "zig-directory-reader"
  service_account_email   = module.zig_directory_identity.runtime_sa_email
  allow_unauthenticated   = false
  health_path             = "/status"
  max_instances           = 4
  max_request_concurrency = 64
  startup_probe           = local.zig_directory_startup_probe

  env_vars = {
    BUCKET = google_storage_bucket.zig_directory_snapshots.name
  }

  depends_on = [module.zig_directory_identity]
}

module "zig_directory_search" {
  source = "../modules/cloud-run"

  project_id              = var.project_id
  region                  = var.region
  service_name            = "zig-directory-search"
  service_account_email   = module.zig_directory_identity.runtime_sa_email
  allow_unauthenticated   = false
  health_path             = "/status"
  max_instances           = 4
  max_request_concurrency = 4
  startup_probe           = local.zig_directory_startup_probe

  env_vars = {
    BUCKET      = google_storage_bucket.zig_directory_snapshots.name
    MAX_WAITING = "8"
    WORKERS     = "4"
  }

  depends_on = [module.zig_directory_identity]
}

resource "google_cloud_run_v2_service_iam_member" "zig_directory_reader_invoker" {
  project  = var.project_id
  location = var.region
  name     = module.zig_directory_reader.service_name
  role     = "roles/run.invoker"
  member   = "serviceAccount:${module.zig_directory_identity.runtime_sa_email}"
}

resource "google_cloud_run_v2_service_iam_member" "zig_directory_search_invoker" {
  project  = var.project_id
  location = var.region
  name     = module.zig_directory_search.service_name
  role     = "roles/run.invoker"
  member   = "serviceAccount:${module.zig_directory_identity.runtime_sa_email}"
}

module "zig_directory_web" {
  source = "../modules/cloud-run"

  project_id            = var.project_id
  region                = var.region
  service_name          = "zig-directory-web"
  service_account_email = module.zig_directory_identity.runtime_sa_email
  health_path           = "/healthz"
  max_instances         = 4
  startup_probe         = local.zig_directory_startup_probe

  env_vars = {
    GOOGLE_ID_TOKENS = "1"
    KV_PATH          = "/tmp/kv.sqlite"
    READER_URL       = module.zig_directory_reader.service_url
    SEARCH_URL       = module.zig_directory_search.service_url
  }

  depends_on = [module.zig_directory_identity]
}
