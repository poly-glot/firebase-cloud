data "google_project" "this" {
  project_id = var.project_id
}

locals {
  app_engine_default_sa = "${var.project_id}@appspot.gserviceaccount.com"
  compute_default_sa    = "${data.google_project.this.number}-compute@developer.gserviceaccount.com"
}

resource "google_project_iam_member" "compute_default_builder" {
  member  = "serviceAccount:${local.compute_default_sa}"
  project = var.project_id
  role    = "roles/cloudbuild.builds.builder"
}

resource "google_service_account_iam_member" "openguessr_function_deployer" {
  for_each = {
    app_engine = local.app_engine_default_sa
    compute    = local.compute_default_sa
  }

  member             = "serviceAccount:${module.openguessr_identity.ci_cd_sa_email}"
  role               = "roles/iam.serviceAccountUser"
  service_account_id = "projects/${var.project_id}/serviceAccounts/${each.value}"
}
