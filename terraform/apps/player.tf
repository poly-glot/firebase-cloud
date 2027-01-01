locals {
  player_oke_subject = "system:serviceaccount:player:player"
  player_oke_member  = "principal://iam.googleapis.com/${google_iam_workload_identity_pool.oke.name}/subject/${local.player_oke_subject}"
}

module "player_identity" {
  source = "../modules/app-identity"

  project_id    = var.project_id
  app_name      = "player"
  github_org    = var.github_org
  github_repo   = "kids-player"
  wif_pool_id   = var.wif_pool_id
  wif_pool_name = var.wif_pool_name

  ci_cd_roles = []

  runtime_roles = [
    "roles/logging.logWriter",
    "roles/monitoring.metricWriter",
  ]
}

resource "google_secret_manager_secret" "player_panel_password" {
  project   = var.project_id
  secret_id = "player-panel-password"

  labels = {
    app = "player"
  }

  replication {
    auto {}
  }
}

resource "random_password" "player_panel" {
  length  = 24
  special = false
}

resource "google_secret_manager_secret_version" "player_panel_password" {
  secret      = google_secret_manager_secret.player_panel_password.id
  secret_data = random_password.player_panel.result
}

resource "google_storage_bucket" "player_data" {
  project                     = var.project_id
  name                        = "${var.project_id}-player-data"
  location                    = var.region
  uniform_bucket_level_access = true
  force_destroy               = false

  lifecycle_rule {
    action {
      type = "Delete"
    }
    condition {
      age            = 1
      matches_prefix = ["uploads/"]
    }
  }
}

resource "google_storage_bucket_iam_member" "player_data_runtime_admin" {
  bucket = google_storage_bucket.player_data.name
  role   = "roles/storage.objectUser"
  member = "serviceAccount:${module.player_identity.runtime_sa_email}"
}

resource "google_iam_workload_identity_pool" "oke" {
  provider = google-beta
  project  = var.project_id

  workload_identity_pool_id = "oke-cluster"
}

resource "google_iam_workload_identity_pool_provider" "junaid_cluster" {
  provider = google-beta
  project  = var.project_id

  workload_identity_pool_id          = google_iam_workload_identity_pool.oke.workload_identity_pool_id
  workload_identity_pool_provider_id = "junaid-cluster"

  attribute_mapping = {
    "google.subject" = "assertion.sub"
  }

  attribute_condition = "assertion.sub == '${local.player_oke_subject}'"

  oidc {
    issuer_uri = "https://kubernetes.default.svc.cluster.local"
    jwks_json  = file("${path.module}/oke-jwks.json")
  }
}

resource "google_storage_bucket_iam_member" "player_data_oke_admin" {
  bucket = google_storage_bucket.player_data.name
  role   = "roles/storage.objectUser"
  member = local.player_oke_member
}

resource "google_service_account_iam_member" "player_oke_signs_links" {
  service_account_id = "projects/${var.project_id}/serviceAccounts/${module.player_identity.runtime_sa_email}"
  role               = "roles/iam.serviceAccountTokenCreator"
  member             = local.player_oke_member
}
