locals {
  firebase_browser_key_apis = [
    "fcmregistrations.googleapis.com",
    "firebasedatabase.googleapis.com",
    "firebaseinstallations.googleapis.com",
    "firestore.googleapis.com",
    "identitytoolkit.googleapis.com",
    "securetoken.googleapis.com",
  ]
}

resource "google_apikeys_key" "firebase_browser" {
  provider     = google-beta
  project      = var.project_id
  name         = "d6053421-b9a7-4ff7-8e3d-68d1e83d6fc4"
  display_name = "Browser key (auto created by Firebase)"

  restrictions {
    dynamic "api_targets" {
      for_each = local.firebase_browser_key_apis

      content {
        service = api_targets.value
      }
    }
  }

  lifecycle {
    prevent_destroy = true
  }
}
