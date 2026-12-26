# ─────────────────────────────────────────────────────────────
# zig-directory spend brake
# ─────────────────────────────────────────────────────────────
# A billing budget cannot stop spend (its data lags hours and no
# identity here may act on the billing account), so this job meters
# the month's Cloud Run usage every 15 minutes and removes public
# access from the front when the estimate reaches the threshold.
# ─────────────────────────────────────────────────────────────

locals {
  zig_directory_spend_brake_usd = 16

  zig_directory_spend_sizes = merge(
    {
      for service in [
        module.zig_directory_facts,
        module.zig_directory_reader,
        module.zig_directory_search,
        module.zig_directory_web,
        module.zig_directory_writer,
      ] : service.service_name => local.zig_directory_service_size
    },
    {
      "zig-directory-merge"       = local.zig_directory_merge_size
      "zig-directory-spend-brake" = local.zig_directory_service_size
    },
  )
}

resource "google_service_account" "zig_directory_spend_brake" {
  project      = var.project_id
  account_id   = "zig-directory-spend-brake"
  display_name = "zig-directory spend brake"
}

resource "google_project_iam_member" "zig_directory_spend_brake" {
  for_each = toset([
    "roles/logging.logWriter",
    "roles/monitoring.viewer",
  ])

  project = var.project_id
  role    = each.value
  member  = "serviceAccount:${google_service_account.zig_directory_spend_brake.email}"
}

# run.admin is the narrowest predefined role with run.services.setIamPolicy; bound to the front only.
resource "google_cloud_run_v2_service_iam_member" "zig_directory_spend_brake_web_admin" {
  project  = var.project_id
  location = var.region
  name     = module.zig_directory_web.service_name
  role     = "roles/run.admin"
  member   = "serviceAccount:${google_service_account.zig_directory_spend_brake.email}"
}

resource "google_cloud_run_v2_job" "zig_directory_spend_brake" {
  provider = google-beta
  project  = var.project_id
  name     = "zig-directory-spend-brake"
  location = var.region

  deletion_protection = false

  template {
    template {
      service_account = google_service_account.zig_directory_spend_brake.email
      max_retries     = 0
      timeout         = "300s"

      containers {
        image   = "python:3.12-slim"
        command = ["python3", "-c", file("${path.module}/zig-directory/spend_brake.py")]

        env {
          name  = "ZIG_SPEND_PROJECT"
          value = var.project_id
        }

        env {
          name  = "ZIG_SPEND_REGION"
          value = var.region
        }

        env {
          name  = "ZIG_SPEND_WEB_SERVICE"
          value = module.zig_directory_web.service_name
        }

        env {
          name  = "ZIG_SPEND_SIZES"
          value = jsonencode(local.zig_directory_spend_sizes)
        }

        env {
          name  = "ZIG_SPEND_BRAKE_USD"
          value = tostring(local.zig_directory_spend_brake_usd)
        }

        resources {
          limits = {
            cpu    = "1"
            memory = "512Mi"
          }
        }
      }
    }
  }

  depends_on = [
    google_project_iam_member.zig_directory_spend_brake,
    google_cloud_run_v2_service_iam_member.zig_directory_spend_brake_web_admin,
  ]
}

resource "google_service_account" "zig_directory_spend_brake_scheduler" {
  project      = var.project_id
  account_id   = "zig-directory-brake-scheduler"
  display_name = "zig-directory spend brake scheduler"
}

resource "google_cloud_run_v2_job_iam_member" "zig_directory_spend_brake_invoker" {
  project  = var.project_id
  location = var.region
  name     = google_cloud_run_v2_job.zig_directory_spend_brake.name
  role     = "roles/run.invoker"
  member   = "serviceAccount:${google_service_account.zig_directory_spend_brake_scheduler.email}"
}

resource "google_cloud_scheduler_job" "zig_directory_spend_brake" {
  project     = var.project_id
  region      = var.region
  name        = "zig-directory-spend-brake"
  description = "Every 15 minutes: estimate the month's zig-directory spend and pull public access at the threshold"
  schedule    = "*/15 * * * *"
  time_zone   = "UTC"

  http_target {
    uri         = "https://run.googleapis.com/v2/projects/${var.project_id}/locations/${var.region}/jobs/${google_cloud_run_v2_job.zig_directory_spend_brake.name}:run"
    http_method = "POST"
    body        = base64encode("{}")

    oauth_token {
      service_account_email = google_service_account.zig_directory_spend_brake_scheduler.email
      scope                 = "https://www.googleapis.com/auth/cloud-platform"
    }
  }

  retry_config {
    max_backoff_duration = "300s"
    max_doublings        = 3
    min_backoff_duration = "5s"
    retry_count          = 3
  }

  depends_on = [google_cloud_run_v2_job_iam_member.zig_directory_spend_brake_invoker]
}

resource "google_monitoring_notification_channel" "zig_directory_spend_email" {
  project      = var.project_id
  display_name = "Zig directory spend alerts"
  type         = "email"

  labels = {
    email_address = var.devbox_alert_email
  }
}

resource "google_monitoring_alert_policy" "zig_directory_spend_brake" {
  project      = var.project_id
  display_name = "zig-directory spend reached the brake threshold"
  combiner     = "OR"

  conditions {
    display_name = "Spend brake logged that the threshold was reached"

    condition_matched_log {
      filter = "resource.type=\"cloud_run_job\" AND resource.labels.job_name=\"${google_cloud_run_v2_job.zig_directory_spend_brake.name}\" AND jsonPayload.message=\"zig-directory spend reached threshold\""
    }
  }

  alert_strategy {
    notification_rate_limit {
      period = "3600s"
    }
  }

  documentation {
    content   = "The month's zig-directory estimate reached the threshold. Read the zig-directory-spend-brake job log for the message that follows. \"zig-directory spend brake pulled\" means public access to zig-directory-web was removed, so the site now answers 403. \"zig-directory spend brake failed\" means removing access failed, so the site may still be public and spending: remove it with `gcloud run services remove-iam-policy-binding zig-directory-web --project ${var.project_id} --region ${var.region} --member=allUsers --role=roles/run.invoker`. Restore access with `gcloud run services add-iam-policy-binding zig-directory-web --project ${var.project_id} --region ${var.region} --member=allUsers --role=roles/run.invoker`. The next Terraform apply restores it too; either way the brake pulls again within 15 minutes while the month's estimate stays over the threshold. The estimate resets on the 1st of the month (UTC)."
    mime_type = "text/markdown"
  }

  notification_channels = [google_monitoring_notification_channel.zig_directory_spend_email.id]
}

resource "google_monitoring_alert_policy" "zig_directory_spend_brake_failing" {
  project      = var.project_id
  display_name = "zig-directory spend brake not completing"
  combiner     = "OR"

  conditions {
    display_name = "No successful spend check for an hour"

    condition_threshold {
      filter                  = "resource.type=\"cloud_run_job\" AND resource.labels.job_name=\"${google_cloud_run_v2_job.zig_directory_spend_brake.name}\" AND metric.type=\"run.googleapis.com/job/completed_execution_count\" AND metric.labels.result=\"succeeded\""
      comparison              = "COMPARISON_LT"
      duration                = "60s"
      evaluation_missing_data = "EVALUATION_MISSING_DATA_ACTIVE"
      threshold_value         = 1

      aggregations {
        alignment_period   = "3600s"
        per_series_aligner = "ALIGN_DELTA"
      }
    }
  }

  documentation {
    content   = "The zig-directory spend brake runs every 15 minutes and has not succeeded for an hour, so nothing is limiting zig-directory spend. Read the zig-directory-spend-brake job log, and check that its Cloud Scheduler job is still running."
    mime_type = "text/markdown"
  }

  notification_channels = [google_monitoring_notification_channel.zig_directory_spend_email.id]
}
