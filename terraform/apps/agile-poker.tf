locals {
  agile_poker_domains = ["agile-poker-junaid.web.app", "agile.junaid.guru"]
}

module "agile_poker_identity" {
  source = "../modules/app-identity"

  app_name      = "agile-poker"
  github_org    = var.github_org
  github_repo   = "agile-poker"
  project_id    = var.project_id
  wif_pool_id   = var.wif_pool_id
  wif_pool_name = var.wif_pool_name

  ci_cd_roles = [
    "roles/artifactregistry.writer",
    "roles/cloudscheduler.admin",
    "roles/firebasehosting.admin",
    "roles/serviceusage.serviceUsageConsumer",
  ]

  runtime_roles = [
    "roles/firebaseauth.viewer",
    "roles/firebasedatabase.admin",
  ]
}

resource "google_service_account_iam_member" "agile_poker_signs_as_itself" {
  member             = "serviceAccount:${module.agile_poker_identity.runtime_sa_email}"
  role               = "roles/iam.serviceAccountTokenCreator"
  service_account_id = "projects/${var.project_id}/serviceAccounts/${module.agile_poker_identity.runtime_sa_email}"
}

module "agile_poker_hosting" {
  source = "../modules/hosting"

  project_id = var.project_id
  site_id    = "agile-poker-junaid"
}

resource "google_firebase_database_instance" "agile_poker" {
  provider = google-beta

  instance_id = "${var.project_id}-agile-poker"
  project     = var.project_id
  region      = "europe-west1"
  type        = "USER_DATABASE"
}

resource "google_apikeys_key" "agile_poker_browser" {
  provider = google-beta

  display_name = "Agile Poker browser key"
  name         = "agile-poker-browser"
  project      = var.project_id

  restrictions {
    browser_key_restrictions {
      allowed_referrers = [for domain in local.agile_poker_domains : "https://${domain}/*"]
    }

    api_targets {
      service = "firebaseappcheck.googleapis.com"
    }
    api_targets {
      service = "identitytoolkit.googleapis.com"
    }
    api_targets {
      service = "securetoken.googleapis.com"
    }
  }
}

resource "google_firebase_web_app" "agile_poker" {
  provider = google-beta

  api_key_id   = google_apikeys_key.agile_poker_browser.uid
  display_name = "Agile Poker"
  project      = var.project_id
}

resource "google_recaptcha_enterprise_key" "agile_poker" {
  display_name = "Agile Poker"
  project      = var.project_id

  web_settings {
    allowed_domains  = local.agile_poker_domains
    integration_type = "SCORE"
  }
}

resource "google_firebase_app_check_recaptcha_enterprise_config" "agile_poker" {
  provider = google-beta

  app_id    = google_firebase_web_app.agile_poker.app_id
  project   = var.project_id
  site_key  = google_recaptcha_enterprise_key.agile_poker.name
  token_ttl = "86400s"
}
