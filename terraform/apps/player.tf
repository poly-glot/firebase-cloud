locals {
  player_container_user   = 10001
  player_largest_video_mb = "1024"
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

resource "google_secret_manager_secret_iam_member" "player_panel_password_read" {
  project   = var.project_id
  secret_id = google_secret_manager_secret.player_panel_password.secret_id
  role      = "roles/secretmanager.secretAccessor"
  member    = "serviceAccount:${module.player_identity.runtime_sa_email}"
}

resource "google_storage_bucket" "player_data" {
  project                     = var.project_id
  name                        = "${var.project_id}-player-data"
  location                    = var.region
  uniform_bucket_level_access = true
  force_destroy               = false
}

resource "google_storage_bucket_iam_member" "player_data_runtime_admin" {
  bucket = google_storage_bucket.player_data.name
  role   = "roles/storage.objectUser"
  member = "serviceAccount:${module.player_identity.runtime_sa_email}"
}

resource "google_cloud_run_v2_job" "player_import" {
  provider = google-beta
  project  = var.project_id
  name     = "player-import"
  location = var.region

  deletion_protection = false

  template {
    template {
      service_account = module.player_identity.runtime_sa_email
      max_retries     = 0
      timeout         = "3600s"

      volumes {
        name = "data"
        gcs {
          bucket    = google_storage_bucket.player_data.name
          read_only = false
          mount_options = [
            "gid=${local.player_container_user}",
            "uid=${local.player_container_user}",
          ]
        }
      }

      containers {
        image = "us-docker.pkg.dev/cloudrun/container/job"

        resources {
          limits = {
            cpu    = "2"
            memory = "4Gi"
          }
        }

        volume_mounts {
          name       = "data"
          mount_path = "/data"
        }

        env {
          name  = "MAX_UPLOAD_MB"
          value = local.player_largest_video_mb
        }
      }
    }
  }

  lifecycle {
    ignore_changes = [
      template[0].template[0].containers[0].image,
    ]
  }

  depends_on = [google_storage_bucket_iam_member.player_data_runtime_admin]
}

resource "google_cloud_run_v2_job_iam_member" "player_import_runner" {
  project  = var.project_id
  location = var.region
  name     = google_cloud_run_v2_job.player_import.name
  role     = "roles/run.jobsExecutorWithOverrides"
  member   = "serviceAccount:${module.player_identity.runtime_sa_email}"
}

resource "google_cloud_run_v2_service" "player" {
  provider = google-beta
  project  = var.project_id
  name     = "player"
  location = var.region

  deletion_protection = false
  ingress             = "INGRESS_TRAFFIC_ALL"

  scaling {
    manual_instance_count = 0
    min_instance_count    = 0
  }

  template {
    service_account = module.player_identity.runtime_sa_email

    scaling {
      min_instance_count = 0
      max_instance_count = 1
    }

    volumes {
      name = "data"
      gcs {
        bucket    = google_storage_bucket.player_data.name
        read_only = false
        mount_options = [
          "gid=${local.player_container_user}",
          "uid=${local.player_container_user}",
        ]
      }
    }

    containers {
      image = "us-docker.pkg.dev/cloudrun/container/hello"

      resources {
        limits = {
          cpu    = "1"
          memory = "1Gi"
        }
        cpu_idle          = true
        startup_cpu_boost = true
      }

      volume_mounts {
        name       = "data"
        mount_path = "/data"
      }

      startup_probe {
        http_get { path = "/health" }
        period_seconds    = 5
        timeout_seconds   = 3
        failure_threshold = 20
      }

      env {
        name  = "IMPORT_JOB"
        value = google_cloud_run_v2_job.player_import.id
      }

      env {
        name  = "MAX_UPLOAD_MB"
        value = local.player_largest_video_mb
      }

      env {
        name  = "SECURE_COOKIES"
        value = "true"
      }

      env {
        name  = "SERVER_NAME"
        value = "Player"
      }

      env {
        name = "PANEL_PASSWORD"
        value_source {
          secret_key_ref {
            secret  = google_secret_manager_secret.player_panel_password.secret_id
            version = "latest"
          }
        }
      }
    }

    timeout               = "3600s"
    execution_environment = "EXECUTION_ENVIRONMENT_GEN2"
  }

  traffic {
    type    = "TRAFFIC_TARGET_ALLOCATION_TYPE_LATEST"
    percent = 100
  }

  lifecycle {
    ignore_changes = [
      template[0].containers[0].image,
      traffic,
    ]
  }

  depends_on = [
    google_cloud_run_v2_job_iam_member.player_import_runner,
    google_secret_manager_secret_iam_member.player_panel_password_read,
    google_secret_manager_secret_version.player_panel_password,
    google_storage_bucket_iam_member.player_data_runtime_admin,
  ]
}

resource "google_cloud_run_v2_service_iam_member" "player_public" {
  project  = var.project_id
  location = var.region
  name     = google_cloud_run_v2_service.player.name
  role     = "roles/run.invoker"
  member   = "allUsers"
}

resource "google_artifact_registry_repository_iam_member" "player_ci_push" {
  project    = var.project_id
  location   = var.region
  repository = "firebase-cloud"
  role       = "roles/artifactregistry.writer"
  member     = "serviceAccount:${module.player_identity.ci_cd_sa_email}"
}

resource "google_cloud_run_v2_service_iam_member" "player_ci_deploy" {
  project  = var.project_id
  location = var.region
  name     = google_cloud_run_v2_service.player.name
  role     = "roles/run.developer"
  member   = "serviceAccount:${module.player_identity.ci_cd_sa_email}"
}

resource "google_cloud_run_v2_job_iam_member" "player_import_ci_deploy" {
  project  = var.project_id
  location = var.region
  name     = google_cloud_run_v2_job.player_import.name
  role     = "roles/run.developer"
  member   = "serviceAccount:${module.player_identity.ci_cd_sa_email}"
}

resource "google_service_account_iam_member" "player_ci_acts_as_runtime" {
  service_account_id = "projects/${var.project_id}/serviceAccounts/${module.player_identity.runtime_sa_email}"
  role               = "roles/iam.serviceAccountUser"
  member             = "serviceAccount:${module.player_identity.ci_cd_sa_email}"
}

resource "google_firebase_hosting_site" "player" {
  provider = google-beta
  project  = var.project_id
  site_id  = "player-junaid"
}

resource "google_firebase_hosting_version" "player" {
  provider = google-beta
  site_id  = google_firebase_hosting_site.player.site_id

  config {
    rewrites {
      glob = "**"
      run {
        service_id = google_cloud_run_v2_service.player.name
        region     = var.region
      }
    }
  }
}

resource "google_firebase_hosting_release" "player" {
  provider     = google-beta
  site_id      = google_firebase_hosting_site.player.site_id
  version_name = google_firebase_hosting_version.player.name
  message      = "Route all traffic to Cloud Run"
}
