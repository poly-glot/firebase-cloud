# ─────────────────────────────────────────────────────────────
# zig-directory on Cloud Run
# ─────────────────────────────────────────────────────────────
# The web directory at directory.junaid.guru, rebuilt so nothing
# runs between visits. A Deno front is public; the Zig reader,
# search, facts and writer services take calls only from the front's
# service account. The snapshot files live in a private bucket,
# writes go to a change log in Firestore, and a nightly job
# merges the log into the next snapshot.
# ─────────────────────────────────────────────────────────────

locals {
  zig_directory_firestore_env = {
    FIRESTORE_DATABASE = module.zig_directory_firestore.database_name
    FIRESTORE_ENDPOINT = "https://firestore.googleapis.com"
    FIRESTORE_PROJECT  = var.project_id
  }

  zig_directory_domain = "directory.junaid.guru"
  zig_directory_url    = "https://${local.zig_directory_domain}"

  zig_directory_service_size = {
    vcpu       = 1
    memory_gib = 0.5
  }

  zig_directory_merge_size = {
    vcpu       = 4
    memory_gib = 16
  }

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
    "roles/datastore.user",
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

# Expired sessions, rate-limit counters and OAuth records are
# refused on read by the app; this only deletes them afterwards.
resource "google_firestore_field" "zig_directory_expire_at" {
  for_each = toset([
    "oauth_clients",
    "oauth_codes",
    "oauth_refresh_tokens",
    "rate_limit",
    "sessions",
  ])

  project    = var.project_id
  database   = module.zig_directory_firestore.database_name
  collection = each.value
  field      = "expireAt"

  ttl_config {}
}

module "zig_directory_hosting" {
  source = "../modules/hosting"

  project_id = var.project_id
  site_id    = "zig-directory"
}

resource "google_firebase_hosting_custom_domain" "zig_directory" {
  provider      = google-beta
  project       = var.project_id
  site_id       = module.zig_directory_hosting.site_id
  custom_domain = local.zig_directory_domain

  wait_dns_verification = false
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
  cpu                     = tostring(local.zig_directory_service_size.vcpu)
  memory                  = "${local.zig_directory_service_size.memory_gib * 1024}Mi"

  env_vars = merge(local.zig_directory_firestore_env, {
    BUCKET = google_storage_bucket.zig_directory_snapshots.name
  })

  depends_on = [module.zig_directory_identity]
}

module "zig_directory_search" {
  source = "../modules/cloud-run"

  project_id              = var.project_id
  region                  = var.region
  service_name            = "zig-directory-search"
  cpu_idle                = false
  service_account_email   = module.zig_directory_identity.runtime_sa_email
  allow_unauthenticated   = false
  health_path             = "/status"
  max_instances           = 4
  max_request_concurrency = 4
  startup_probe           = local.zig_directory_startup_probe
  cpu                     = tostring(local.zig_directory_service_size.vcpu)
  memory                  = "${local.zig_directory_service_size.memory_gib * 1024}Mi"

  env_vars = merge(local.zig_directory_firestore_env, {
    BUCKET      = google_storage_bucket.zig_directory_snapshots.name
    MAX_WAITING = "8"
    WORKERS     = "4"
  })

  depends_on = [module.zig_directory_identity]
}

module "zig_directory_facts" {
  source = "../modules/cloud-run"

  project_id              = var.project_id
  region                  = var.region
  service_name            = "zig-directory-facts"
  cpu_idle                = false
  service_account_email   = module.zig_directory_identity.runtime_sa_email
  allow_unauthenticated   = false
  health_path             = "/status"
  max_instances           = 4
  max_request_concurrency = 2
  startup_probe           = local.zig_directory_startup_probe
  cpu                     = tostring(local.zig_directory_service_size.vcpu)
  memory                  = "${local.zig_directory_service_size.memory_gib * 1024}Mi"

  env_vars = merge(local.zig_directory_firestore_env, {
    BUCKET      = google_storage_bucket.zig_directory_snapshots.name
    MAX_WAITING = "8"
    WORKERS     = "2"
  })

  depends_on = [module.zig_directory_identity]
}

module "zig_directory_writer" {
  source = "../modules/cloud-run"

  project_id              = var.project_id
  region                  = var.region
  service_name            = "zig-directory-writer"
  service_account_email   = module.zig_directory_identity.runtime_sa_email
  allow_unauthenticated   = false
  health_path             = "/status"
  max_instances           = 1
  max_request_concurrency = 16
  startup_probe           = local.zig_directory_startup_probe
  cpu                     = tostring(local.zig_directory_service_size.vcpu)
  memory                  = "${local.zig_directory_service_size.memory_gib * 1024}Mi"

  env_vars = merge(local.zig_directory_firestore_env, {
    BUCKET    = google_storage_bucket.zig_directory_snapshots.name
    MERGE_JOB = "projects/${var.project_id}/locations/${var.region}/jobs/${google_cloud_run_v2_job.zig_directory_merge.name}"
  })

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

resource "google_cloud_run_v2_service_iam_member" "zig_directory_facts_invoker" {
  project  = var.project_id
  location = var.region
  name     = module.zig_directory_facts.service_name
  role     = "roles/run.invoker"
  member   = "serviceAccount:${module.zig_directory_identity.runtime_sa_email}"
}

resource "google_cloud_run_v2_service_iam_member" "zig_directory_writer_invoker" {
  project  = var.project_id
  location = var.region
  name     = module.zig_directory_writer.service_name
  role     = "roles/run.invoker"
  member   = "serviceAccount:${module.zig_directory_identity.runtime_sa_email}"
}

resource "random_password" "zig_directory_seed_admin" {
  length  = 32
  special = false
}

resource "google_secret_manager_secret" "zig_directory_seed_admin_password" {
  project   = var.project_id
  secret_id = "zig-directory-seed-admin-password"

  replication {
    auto {}
  }

  labels = {
    app = "zig-directory"
  }
}

resource "google_secret_manager_secret_version" "zig_directory_seed_admin_password" {
  secret      = google_secret_manager_secret.zig_directory_seed_admin_password.id
  secret_data = random_password.zig_directory_seed_admin.result
}

resource "google_secret_manager_secret_iam_member" "zig_directory_seed_admin_password_read" {
  project   = var.project_id
  secret_id = google_secret_manager_secret.zig_directory_seed_admin_password.secret_id
  role      = "roles/secretmanager.secretAccessor"
  member    = "serviceAccount:${module.zig_directory_identity.runtime_sa_email}"
}

# Signs the access tokens of MCP clients. The web front derives the
# public key it serves from this one. A new key ends every issued
# access token; clients then refresh or sign in again.
resource "tls_private_key" "zig_directory_mcp_jwt" {
  algorithm = "RSA"
  rsa_bits  = 2048
}

resource "google_secret_manager_secret" "zig_directory_mcp_jwt_private_key" {
  project   = var.project_id
  secret_id = "zig-directory-mcp-jwt-private-key"

  replication {
    auto {}
  }

  labels = {
    app = "zig-directory"
  }
}

resource "google_secret_manager_secret_version" "zig_directory_mcp_jwt_private_key" {
  secret      = google_secret_manager_secret.zig_directory_mcp_jwt_private_key.id
  secret_data = tls_private_key.zig_directory_mcp_jwt.private_key_pem_pkcs8
}

resource "google_secret_manager_secret_iam_member" "zig_directory_mcp_jwt_private_key_read" {
  project   = var.project_id
  secret_id = google_secret_manager_secret.zig_directory_mcp_jwt_private_key.secret_id
  role      = "roles/secretmanager.secretAccessor"
  member    = "serviceAccount:${module.zig_directory_identity.runtime_sa_email}"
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
  cpu                   = tostring(local.zig_directory_service_size.vcpu)
  memory                = "${local.zig_directory_service_size.memory_gib * 1024}Mi"

  env_vars = merge(local.zig_directory_firestore_env, {
    GOOGLE_ID_TOKENS    = "1"
    KV_PATH             = "/tmp/kv.sqlite"
    FACTS_URL           = module.zig_directory_facts.service_url
    MCP_RESOURCE_URL    = "${local.zig_directory_url}/mcp"
    OAUTH_ISSUER_URL    = "${local.zig_directory_url}/auth"
    READER_URL          = module.zig_directory_reader.service_url
    SEARCH_URL          = module.zig_directory_search.service_url
    SEED_ADMIN_EMAIL    = "admin@directory.junaid.guru"
    SEED_ADMIN_USERNAME = "admin"
    WRITER_URL          = module.zig_directory_writer.service_url
  })

  secret_env_vars = {
    MCP_JWT_PRIVATE_KEY_PEM = google_secret_manager_secret.zig_directory_mcp_jwt_private_key.secret_id
    SEED_ADMIN_PASSWORD     = google_secret_manager_secret.zig_directory_seed_admin_password.secret_id
  }

  depends_on = [
    module.zig_directory_identity,
    google_secret_manager_secret_iam_member.zig_directory_mcp_jwt_private_key_read,
    google_secret_manager_secret_iam_member.zig_directory_seed_admin_password_read,
    google_secret_manager_secret_version.zig_directory_mcp_jwt_private_key,
    google_secret_manager_secret_version.zig_directory_seed_admin_password,
  ]
}

# ── Merge job ───────────────────────────────────────────────
# Folds the change log into the next snapshot generation. It is
# the only identity that may write snapshot files at run time.

resource "google_service_account" "zig_directory_merge" {
  project      = var.project_id
  account_id   = "zig-directory-merge"
  display_name = "zig-directory merge job"
}

resource "google_project_iam_member" "zig_directory_merge_roles" {
  for_each = toset([
    "roles/datastore.user",
    "roles/logging.logWriter",
  ])

  project = var.project_id
  role    = each.value
  member  = "serviceAccount:${google_service_account.zig_directory_merge.email}"
}

resource "google_storage_bucket_iam_member" "zig_directory_snapshots_merge_admin" {
  bucket = google_storage_bucket.zig_directory_snapshots.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.zig_directory_merge.email}"
}

resource "google_cloud_run_v2_job" "zig_directory_merge" {
  provider = google-beta
  project  = var.project_id
  name     = "zig-directory-merge"
  location = var.region

  deletion_protection = false

  template {
    template {
      service_account       = google_service_account.zig_directory_merge.email
      max_retries           = 0
      timeout               = "3600s"
      execution_environment = "EXECUTION_ENVIRONMENT_GEN2"

      containers {
        image = "us-docker.pkg.dev/cloudrun/container/job:latest"

        dynamic "env" {
          for_each = merge(local.zig_directory_firestore_env, {
            BUCKET = google_storage_bucket.zig_directory_snapshots.name
          })
          content {
            name  = env.key
            value = env.value
          }
        }

        resources {
          limits = {
            cpu    = tostring(local.zig_directory_merge_size.vcpu)
            memory = "${local.zig_directory_merge_size.memory_gib}Gi"
          }
        }
      }
    }
  }

  lifecycle {
    ignore_changes = [template[0].template[0].containers[0].image]
  }

  depends_on = [
    google_project_iam_member.zig_directory_merge_roles,
    google_storage_bucket_iam_member.zig_directory_snapshots_merge_admin,
  ]
}

resource "google_cloud_run_v2_job_iam_member" "zig_directory_merge_invoker" {
  project  = var.project_id
  location = var.region
  name     = google_cloud_run_v2_job.zig_directory_merge.name
  role     = "roles/run.invoker"
  member   = "serviceAccount:${google_service_account.zig_directory_merge.email}"
}

# The writer starts the job with an argument override (verify or rebuild).
# run.invoker lacks run.jobs.runWithOverrides, so this role is bound to the one job.
resource "google_cloud_run_v2_job_iam_member" "zig_directory_merge_runtime_executor" {
  project  = var.project_id
  location = var.region
  name     = google_cloud_run_v2_job.zig_directory_merge.name
  role     = "roles/run.jobsExecutorWithOverrides"
  member   = "serviceAccount:${module.zig_directory_identity.runtime_sa_email}"
}

resource "google_cloud_scheduler_job" "zig_directory_merge" {
  project     = var.project_id
  region      = var.region
  name        = "zig-directory-merge-nightly"
  description = "Nightly merge of the zig-directory change log into the next snapshot"
  schedule    = "15 3 * * *"
  time_zone   = "UTC"

  http_target {
    uri         = "https://run.googleapis.com/v2/projects/${var.project_id}/locations/${var.region}/jobs/${google_cloud_run_v2_job.zig_directory_merge.name}:run"
    http_method = "POST"
    body        = base64encode("{}")

    oauth_token {
      service_account_email = google_service_account.zig_directory_merge.email
      scope                 = "https://www.googleapis.com/auth/cloud-platform"
    }
  }

  retry_config {
    max_backoff_duration = "300s"
    max_doublings        = 3
    min_backoff_duration = "5s"
    retry_count          = 1
  }

  depends_on = [google_cloud_run_v2_job_iam_member.zig_directory_merge_invoker]
}

resource "google_service_account_iam_member" "zig_directory_merge_deployer" {
  member             = "serviceAccount:${module.zig_directory_identity.ci_cd_sa_email}"
  role               = "roles/iam.serviceAccountUser"
  service_account_id = google_service_account.zig_directory_merge.name
}
