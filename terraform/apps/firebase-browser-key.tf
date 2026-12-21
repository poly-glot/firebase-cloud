locals {
  firebase_browser_key_apis = [
    "fcmregistrations.googleapis.com",
    "firebasedatabase.googleapis.com",
    "firebaseinstallations.googleapis.com",
    "firestore.googleapis.com",
    "identitytoolkit.googleapis.com",
    "securetoken.googleapis.com",
  ]

  firebase_browser_key_domains = [
    "drive.junaid.guru",
    "fir-cloud-491613.firebaseapp.com",
    "fir-cloud-491613.web.app",
    "hooklab.junaid.guru",
    "hooklab.web.app",
    "mocktail-fd0ff.web.app",
    "mocktail.junaid.guru",
    "openguessr.junaid.guru",
    "openguessr.web.app",
    "personal-drive-junaid.web.app",
    "visual-claude-junaid.web.app",
  ]
}

resource "google_apikeys_key" "firebase_browser" {
  provider     = google-beta
  project      = var.project_id
  name         = "d6053421-b9a7-4ff7-8e3d-68d1e83d6fc4"
  display_name = "Browser key (auto created by Firebase)"

  restrictions {
    browser_key_restrictions {
      allowed_referrers = [for domain in local.firebase_browser_key_domains : "https://${domain}/*"]
    }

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
