locals {
  devbox_profiles = {
    "europe-west8" = {
      machine_type        = "c3-standard-8"
      disk_type           = "pd-ssd"
      core_sku            = "6457-4136-F990"
      ram_sku             = "3C26-0759-4961"
      vcpus               = 8
      memory_gib          = 32
      expected_hourly_usd = 0.046416
    }
    "europe-west1" = {
      machine_type        = "n4-standard-8"
      disk_type           = "hyperdisk-balanced"
      core_sku            = "CD45-8525-5FD0"
      ram_sku             = "D390-CCDD-2811"
      vcpus               = 8
      memory_gib          = 32
      expected_hourly_usd = 0.05184
    }
  }

  devbox_zones = {
    "europe-west8-b" = null
  }

  devbox_sites = {
    for zone, snapshot in local.devbox_zones : zone => merge(
      local.devbox_profiles[join("-", slice(split("-", zone), 0, 2))],
      { region = join("-", slice(split("-", zone), 0, 2)), snapshot = snapshot },
    )
  }

  devbox_regions = toset([for site in local.devbox_sites : site.region])

  devbox_secrets = toset(["devbox-claude-token", "devbox-docker-config", "devbox-github-token", "devbox-oci-api-key", "devbox-oci-config", "devbox-vnc-password"])

  devbox_labels = { app = "devbox" }
}

resource "google_service_account" "devbox" {
  project      = var.project_id
  account_id   = "devbox"
  display_name = "Cloud dev box"
}

resource "google_project_iam_member" "devbox" {
  for_each = toset([
    "roles/logging.logWriter",
    "roles/monitoring.metricWriter",
    "roles/viewer",
  ])

  project = var.project_id
  role    = each.value
  member  = "serviceAccount:${google_service_account.devbox.email}"
}

resource "google_secret_manager_secret" "devbox" {
  for_each = local.devbox_secrets

  project   = var.project_id
  secret_id = each.value
  labels    = local.devbox_labels

  replication {
    auto {}
  }
}

resource "google_secret_manager_secret_iam_member" "devbox" {
  for_each = local.devbox_secrets

  project   = var.project_id
  secret_id = google_secret_manager_secret.devbox[each.value].secret_id
  role      = "roles/secretmanager.secretAccessor"
  member    = "serviceAccount:${google_service_account.devbox.email}"
}

resource "google_compute_firewall" "devbox_allow_iap" {
  project       = var.project_id
  name          = "devbox-allow-iap"
  network       = "default"
  direction     = "INGRESS"
  priority      = 900
  source_ranges = ["35.235.240.0/20"]
  target_tags   = ["devbox"]

  allow {
    protocol = "tcp"
    ports    = ["22", "6080"]
  }
}

resource "google_compute_firewall" "devbox_deny_rest" {
  project       = var.project_id
  name          = "devbox-deny-rest"
  network       = "default"
  direction     = "INGRESS"
  priority      = 1000
  source_ranges = ["0.0.0.0/0"]
  target_tags   = ["devbox"]

  deny {
    protocol = "all"
  }
}

resource "google_compute_resource_policy" "devbox_snapshots" {
  for_each = local.devbox_regions

  project = var.project_id
  name    = "devbox-snapshots"
  region  = each.value

  snapshot_schedule_policy {
    schedule {
      hourly_schedule {
        hours_in_cycle = 4
        start_time     = "00:00"
      }
    }

    retention_policy {
      max_retention_days    = 3
      on_source_disk_delete = "KEEP_AUTO_SNAPSHOTS"
    }

    snapshot_properties {
      labels            = local.devbox_labels
      storage_locations = ["eu"]
    }
  }
}

resource "google_compute_disk" "devbox_data" {
  for_each = local.devbox_sites

  project  = var.project_id
  name     = "devbox-data-${each.key}"
  zone     = each.key
  type     = each.value.disk_type
  size     = 100
  snapshot = each.value.snapshot
  labels   = local.devbox_labels

  lifecycle {
    ignore_changes = [snapshot]
  }
}

resource "google_compute_disk_resource_policy_attachment" "devbox_data" {
  for_each = local.devbox_sites

  project = var.project_id
  name    = google_compute_resource_policy.devbox_snapshots[each.value.region].name
  disk    = google_compute_disk.devbox_data[each.key].name
  zone    = each.key
}

resource "google_compute_instance" "devbox" {
  for_each = local.devbox_sites

  project      = var.project_id
  name         = "devbox-${each.key}"
  zone         = each.key
  machine_type = each.value.machine_type
  tags         = ["devbox"]
  labels       = local.devbox_labels

  scheduling {
    automatic_restart           = false
    instance_termination_action = "STOP"
    preemptible                 = true
    provisioning_model          = "SPOT"
  }

  boot_disk {
    auto_delete = true

    initialize_params {
      image  = "ubuntu-os-cloud/ubuntu-2404-lts-amd64"
      labels = local.devbox_labels
      size   = 30
      type   = each.value.disk_type
    }
  }

  attached_disk {
    device_name = "devbox-data"
    source      = google_compute_disk.devbox_data[each.key].id
  }

  network_interface {
    network = "default"

    access_config {}
  }

  service_account {
    email  = google_service_account.devbox.email
    scopes = ["cloud-platform"]
  }

  shielded_instance_config {
    enable_integrity_monitoring = true
    enable_secure_boot          = true
    enable_vtpm                 = true
  }

  metadata = {
    block-project-ssh-keys = "TRUE"
    enable-oslogin         = "TRUE"
    startup-script         = file("${path.module}/devbox/startup.sh")
  }

  lifecycle {
    ignore_changes = [boot_disk[0].initialize_params[0].image]
  }

  depends_on = [
    google_compute_firewall.devbox_deny_rest,
    google_project_iam_member.devbox,
    google_secret_manager_secret_iam_member.devbox,
  ]
}

resource "google_service_account" "devbox_price_check" {
  project      = var.project_id
  account_id   = "devbox-price-check"
  display_name = "Dev box spot price check"
}

resource "google_project_iam_member" "devbox_price_check_logging" {
  project = var.project_id
  role    = "roles/logging.logWriter"
  member  = "serviceAccount:${google_service_account.devbox_price_check.email}"
}

resource "google_cloud_run_v2_job" "devbox_price_check" {
  provider = google-beta
  project  = var.project_id
  name     = "devbox-price-check"
  location = var.region

  template {
    template {
      service_account = google_service_account.devbox_price_check.email
      max_retries     = 1

      containers {
        image   = "python:3.12-slim"
        command = ["python3", "-c", file("${path.module}/devbox/price_check.py")]

        env {
          name  = "DEVBOX_SITES"
          value = jsonencode(local.devbox_sites)
        }

        env {
          name  = "DEVBOX_PRICE_TOLERANCE"
          value = "1.10"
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

  depends_on = [google_project_iam_member.devbox_price_check_logging]
}

resource "google_service_account" "devbox_price_check_scheduler" {
  project      = var.project_id
  account_id   = "devbox-price-check-scheduler"
  display_name = "Dev box price check scheduler"
}

resource "google_cloud_run_v2_job_iam_member" "devbox_price_check_invoker" {
  project  = var.project_id
  location = var.region
  name     = google_cloud_run_v2_job.devbox_price_check.name
  role     = "roles/run.invoker"
  member   = "serviceAccount:${google_service_account.devbox_price_check_scheduler.email}"
}

resource "google_cloud_scheduler_job" "devbox_price_check" {
  project     = var.project_id
  region      = var.region
  name        = "devbox-price-check-daily"
  description = "Daily check that the dev box spot price is still as expected"
  schedule    = "0 7 * * *"
  time_zone   = "UTC"

  http_target {
    uri         = "https://run.googleapis.com/v2/projects/${var.project_id}/locations/${var.region}/jobs/${google_cloud_run_v2_job.devbox_price_check.name}:run"
    http_method = "POST"
    body        = base64encode("{}")

    oauth_token {
      service_account_email = google_service_account.devbox_price_check_scheduler.email
      scope                 = "https://www.googleapis.com/auth/cloud-platform"
    }
  }

  retry_config {
    max_backoff_duration = "300s"
    max_doublings        = 3
    min_backoff_duration = "5s"
    retry_count          = 3
  }

  depends_on = [google_cloud_run_v2_job_iam_member.devbox_price_check_invoker]
}

resource "google_monitoring_notification_channel" "devbox_email" {
  project      = var.project_id
  display_name = "Dev box alerts"
  type         = "email"

  labels = {
    email_address = var.devbox_alert_email
  }
}

resource "google_monitoring_alert_policy" "devbox_price" {
  project      = var.project_id
  display_name = "Dev box spot price above expected"
  combiner     = "OR"

  conditions {
    display_name = "Price check reported an error"

    condition_matched_log {
      filter = "resource.type=\"cloud_run_job\" AND resource.labels.job_name=\"${google_cloud_run_v2_job.devbox_price_check.name}\" AND severity>=ERROR"
    }
  }

  alert_strategy {
    notification_rate_limit {
      period = "3600s"
    }
  }

  documentation {
    content   = "The dev box spot price is above what you expected, or the daily check failed. Read the devbox-price-check job log, then stop the dev box with: gcloud compute instances stop devbox-ZONE --zone ZONE"
    mime_type = "text/markdown"
  }

  notification_channels = [google_monitoring_notification_channel.devbox_email.id]
}

resource "google_monitoring_alert_policy" "devbox_preempted" {
  project      = var.project_id
  display_name = "Dev box was preempted"
  combiner     = "OR"

  conditions {
    display_name = "Spot VM preempted"

    condition_matched_log {
      filter = "resource.type=\"gce_instance\" AND protoPayload.methodName=\"compute.instances.preempted\" AND protoPayload.resourceName:\"instances/devbox-\""
    }
  }

  alert_strategy {
    notification_rate_limit {
      period = "300s"
    }
  }

  documentation {
    content   = "Google stopped the dev box to reclaim spot capacity. Start it again with: gcloud compute instances start devbox-ZONE --zone ZONE. If the zone has no capacity, follow the move steps in devbox.md."
    mime_type = "text/markdown"
  }

  notification_channels = [google_monitoring_notification_channel.devbox_email.id]
}
