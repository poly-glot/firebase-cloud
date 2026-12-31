# ─────────────────────────────────────────────────────────────
# Firebase-Cloud — Shared GCP/Firebase Infrastructure
# ─────────────────────────────────────────────────────────────
# Central infrastructure repo that provisions:
#   - GCP Project with Firebase enabled
#   - Shared Workload Identity Pool (one pool, per-app providers)
#   - Per-app service accounts, WIF providers, IAM bindings
#   - Per-app Firestore named databases
#   - Firebase Hosting sites
#   - Artifact Registry
#   - Cloud Run services
#   - BigQuery datasets
#
# App repos (webhook, app-two, etc.) contain NO terraform —
# they consume outputs from this repo via GitHub secrets.
# ─────────────────────────────────────────────────────────────

terraform {
  required_version = ">= 1.5"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 6.0"
    }
    google-beta = {
      source  = "hashicorp/google-beta"
      version = "~> 6.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
    tls = {
      source  = "hashicorp/tls"
      version = "~> 4.0"
    }
  }

  # ── Remote State ────────────────────────────────────────────
  backend "gcs" {
    bucket = "firebase-cloud-491613-tf-state"
    prefix = "terraform/state"
  }
}

# ─────────────────────────────────────────────────────────────
# Providers
# ─────────────────────────────────────────────────────────────
provider "google" {
  project = var.project_id
  region  = var.region
}

provider "google-beta" {
  project               = var.project_id
  region                = var.region
  user_project_override = true
  billing_project       = var.project_id
}

# ─────────────────────────────────────────────────────────────
# Data Sources
# ─────────────────────────────────────────────────────────────
data "google_project" "project" {
  project_id = var.project_id
}

# ─────────────────────────────────────────────────────────────
# Project Setup (APIs + Firebase)
# ─────────────────────────────────────────────────────────────
module "project_setup" {
  source = "./modules/project-setup"

  project_id = var.project_id
  region     = var.region

  authorized_domains = [
    "agile-poker-junaid.web.app",
    "agile.junaid.guru",
    "amazing-landing--staging-1yekubu6.web.app",
    "azadi--staging-iqlbgsw6.web.app",
    "azadi-go--staging-cnvooxav.web.app",
    "azadi-helidon--staging-zhykn71q.web.app",
    "drive.junaid.guru",
    "fir-cloud-491613.firebaseapp.com",
    "fir-cloud-491613.web.app",
    "hooklab.junaid.guru",
    "mocktail.junaid.guru",
    "personal-drive-junaid.web.app",
    "visual-claude-junaid.web.app",
  ]
}

# ─────────────────────────────────────────────────────────────
# Shared Workload Identity Pool (ONE pool for all apps)
# ─────────────────────────────────────────────────────────────
module "wif_pool" {
  source = "./modules/wif-pool"

  project_id = var.project_id

  depends_on = [module.project_setup]
}

# ─────────────────────────────────────────────────────────────
# Shared Artifact Registry
# ─────────────────────────────────────────────────────────────
module "artifact_registry" {
  source = "./modules/artifact-registry"

  project_id = var.project_id
  region     = var.region
  repo_id    = var.ar_repo

  depends_on = [module.project_setup]
}

# ─────────────────────────────────────────────────────────────
# Per-App Modules (defined in apps/)
# ─────────────────────────────────────────────────────────────
module "apps" {
  source = "./apps"

  project_id     = var.project_id
  region         = var.region
  github_org     = var.github_org
  wif_pool_id    = module.wif_pool.pool_id
  wif_pool_name  = module.wif_pool.pool_name
  resend_api_key = var.resend_api_key

  azadi_stripe_api_key         = var.azadi_stripe_api_key
  azadi_stripe_webhook_secret  = var.azadi_stripe_webhook_secret
  azadi_stripe_publishable_key = var.azadi_stripe_publishable_key
  azadi_encryption_key         = var.azadi_encryption_key
  azadi_encryption_salt        = var.azadi_encryption_salt

  amazing_landing_encryption_key      = var.amazing_landing_encryption_key
  amazing_landing_admin_password_hash = var.amazing_landing_admin_password_hash

  openguessr_gemini_api_key = var.openguessr_gemini_api_key

  c2pa_demo_signer_key   = var.c2pa_demo_signer_key
  c2pa_demo_modal_key    = var.c2pa_demo_modal_key
  c2pa_demo_modal_secret = var.c2pa_demo_modal_secret

  personal_cloud_deploy_sa = var.personal_cloud_deploy_sa

  unsplash_access_key = var.unsplash_access_key

  devbox_alert_email = var.devbox_alert_email

  visual_claude_owner_email     = var.visual_claude_owner_email
  visual_claude_owner_google_id = var.visual_claude_owner_google_id

  depends_on = [module.project_setup]
}
