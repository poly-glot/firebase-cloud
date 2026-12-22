resource "google_secret_manager_secret_iam_member" "wordpress_admin_pass_read" {
  for_each = toset(["academy", "boxes", "halveron", "legal", "parley", "wealth"])

  member    = "serviceAccount:${each.value}-runtime@${var.project_id}.iam.gserviceaccount.com"
  project   = var.project_id
  role      = "roles/secretmanager.secretAccessor"
  secret_id = "${each.value}-wp-admin-pass"

  depends_on = [module.academy, module.boxes, module.halveron, module.legal, module.parley, module.wealth]
}
