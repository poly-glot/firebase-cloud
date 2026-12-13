resource "google_service_account" "devbox_operator" {
  project      = var.project_id
  account_id   = "devbox-operator"
  display_name = "Dev box operator"
  description  = "Starts, stops, tunnels into and SSHes into the dev box from a laptop"
}

resource "google_project_iam_custom_role" "devbox_operator_project" {
  project     = var.project_id
  role_id     = "devboxOperatorProject"
  title       = "Dev box operator (project)"
  description = "Project-level reads gcloud makes while operating the dev box"
  permissions = [
    "compute.projects.get",
    "compute.zoneOperations.get",
  ]
}

resource "google_project_iam_custom_role" "devbox_operator_instance" {
  project     = var.project_id
  role_id     = "devboxOperatorInstance"
  title       = "Dev box operator (instance)"
  description = "Start, stop and inspect the dev box"
  permissions = [
    "compute.instances.get",
    "compute.instances.getSerialPortOutput",
    "compute.instances.start",
    "compute.instances.stop",
  ]
}

resource "google_project_iam_member" "devbox_operator_project" {
  project = var.project_id
  role    = google_project_iam_custom_role.devbox_operator_project.id
  member  = "serviceAccount:${google_service_account.devbox_operator.email}"
}

resource "google_compute_instance_iam_member" "devbox_operator" {
  for_each = local.devbox_sites

  project       = var.project_id
  zone          = each.key
  instance_name = google_compute_instance.devbox[each.key].name
  role          = google_project_iam_custom_role.devbox_operator_instance.id
  member        = "serviceAccount:${google_service_account.devbox_operator.email}"
}

resource "google_compute_instance_iam_member" "devbox_operator_os_login" {
  for_each = local.devbox_sites

  project       = var.project_id
  zone          = each.key
  instance_name = google_compute_instance.devbox[each.key].name
  role          = "roles/compute.osAdminLogin"
  member        = "serviceAccount:${google_service_account.devbox_operator.email}"
}

resource "google_iap_tunnel_instance_iam_member" "devbox_operator" {
  for_each = local.devbox_sites

  project  = var.project_id
  zone     = each.key
  instance = google_compute_instance.devbox[each.key].name
  role     = "roles/iap.tunnelResourceAccessor"
  member   = "serviceAccount:${google_service_account.devbox_operator.email}"
}

resource "google_service_account_iam_member" "devbox_operator_act_as_devbox" {
  service_account_id = google_service_account.devbox.name
  role               = "roles/iam.serviceAccountUser"
  member             = "serviceAccount:${google_service_account.devbox_operator.email}"
}
