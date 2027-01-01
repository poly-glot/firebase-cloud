# ─────────────────────────────────────────────────────────────
# Terraform import blocks (root module)
# ─────────────────────────────────────────────────────────────
# Adopts resources created out-of-band so terraform manages
# them going forward. Import blocks only work in the root module,
# hence this file lives here rather than alongside the resource
# definitions.
# ─────────────────────────────────────────────────────────────

# Shared OCI HeatWave MySQL credentials (used by mysql-keepalive and any
# future apps that connect to the shared DB). Values populated via
# `gcloud secrets versions add`; terraform owns only the secret shell.
import {
  to = module.apps.google_secret_manager_secret.db_host
  id = "projects/firebase-cloud-491613/secrets/db-host"
}

import {
  to = module.apps.google_secret_manager_secret.db_user
  id = "projects/firebase-cloud-491613/secrets/db-user"
}

import {
  to = module.apps.google_secret_manager_secret.db_pass
  id = "projects/firebase-cloud-491613/secrets/db-pass"
}
# azadi-helidon: identities, database, hosting site and secret shells were created with gcloud on 2026-10-01
# before this definition existed; adopt them so terraform owns them (and grants the IAM roles) going forward.
import {
  to = module.apps.module.azadi_helidon_identity.google_service_account.ci_cd
  id = "projects/firebase-cloud-491613/serviceAccounts/azadi-helidon-ci-cd@firebase-cloud-491613.iam.gserviceaccount.com"
}

import {
  to = module.apps.module.azadi_helidon_identity.google_service_account.runtime
  id = "projects/firebase-cloud-491613/serviceAccounts/azadi-helidon-runtime@firebase-cloud-491613.iam.gserviceaccount.com"
}

import {
  to = module.apps.module.azadi_helidon_identity.google_iam_workload_identity_pool_provider.github
  id = "projects/firebase-cloud-491613/locations/global/workloadIdentityPools/github-actions-pool/providers/azadi-helidon-github"
}

import {
  to = module.apps.module.azadi_helidon_firestore.google_firestore_database.app
  id = "projects/firebase-cloud-491613/databases/azadi-helidon"
}

import {
  to = module.apps.module.azadi_helidon_hosting.google_firebase_hosting_site.default
  id = "projects/firebase-cloud-491613/sites/azadi-helidon"
}

import {
  to = module.apps.google_secret_manager_secret.azadi_helidon["AZADI_ENCRYPTION_KEY"]
  id = "projects/firebase-cloud-491613/secrets/azadi-helidon-encryption-key"
}

import {
  to = module.apps.google_secret_manager_secret.azadi_helidon["AZADI_ENCRYPTION_SALT"]
  id = "projects/firebase-cloud-491613/secrets/azadi-helidon-encryption-salt"
}

import {
  to = module.apps.google_secret_manager_secret.azadi_helidon["RESEND_API_KEY"]
  id = "projects/firebase-cloud-491613/secrets/azadi-helidon-resend-api-key"
}

import {
  to = module.apps.google_secret_manager_secret.azadi_helidon["STRIPE_API_KEY"]
  id = "projects/firebase-cloud-491613/secrets/azadi-helidon-stripe-api-key"
}

import {
  to = module.apps.google_secret_manager_secret.azadi_helidon["STRIPE_WEBHOOK_SECRET"]
  id = "projects/firebase-cloud-491613/secrets/azadi-helidon-stripe-webhook-secret"
}

import {
  to = module.apps.google_secret_manager_secret.azadi_helidon["VITE_STRIPE_PUBLISHABLE_KEY"]
  id = "projects/firebase-cloud-491613/secrets/azadi-helidon-stripe-publishable-key"
}

import {
  to = module.apps.google_secret_manager_secret.airport_web_revalidate
  id = "projects/firebase-cloud-491613/secrets/airport-web-revalidate-secret"
}

import {
  to = module.apps.google_secret_manager_secret.cdc_directory_es_api_key
  id = "projects/firebase-cloud-491613/secrets/cdc-directory-es-api-key"
}

import {
  to = module.apps.google_secret_manager_secret.cdc_directory_kubernetes_token
  id = "projects/firebase-cloud-491613/secrets/cdc-directory-kubernetes-token"
}

# ticketlist: the four SLO burn-rate alert policies were created by the app repo's
# monitoring scripts (2026-07-23 / 2026-10-24). Their ids are referenced by the app's
# deploy and nightly-stress snoozes, so they are adopted rather than recreated.
import {
  to = module.apps.google_monitoring_alert_policy.ticketlist_burn["availability_fast"]
  id = "projects/firebase-cloud-491613/alertPolicies/9293943108776669159"
}

import {
  to = module.apps.google_monitoring_alert_policy.ticketlist_burn["availability_slow"]
  id = "projects/firebase-cloud-491613/alertPolicies/9293943108776665618"
}

import {
  to = module.apps.google_monitoring_alert_policy.ticketlist_burn["journey_fast"]
  id = "projects/firebase-cloud-491613/alertPolicies/2277637459881329925"
}

import {
  to = module.apps.google_monitoring_alert_policy.ticketlist_burn["journey_slow"]
  id = "projects/firebase-cloud-491613/alertPolicies/6098136169788458308"
}

# ticketlist: the nightly-stress job's runtime service account was created by the app repo's
# provision-nightly.sh on 2026-10-26; adopt it so terraform owns it and its project roles.
import {
  to = module.apps.google_service_account.ticketlist_nightly
  id = "projects/firebase-cloud-491613/serviceAccounts/ticketlist-nightly@firebase-cloud-491613.iam.gserviceaccount.com"
}

import {
  for_each = {
    "3DBillableDefaultPerDayPerProject"      = "92de7a38-b41a-495b-b3f1-93885eece85c"
    "BillableDefaultPerDayPerProject"        = "0724f62d-3d7e-4a5a-967a-8e0b42e1624b"
    "BillableUnsignedbucketPerDayPerProject" = "186f788a-fabe-4af6-be91-de3682046a47"
    "MapsGroundingWidgetPerDayPerProject"    = "3cd231f6-1a43-4982-8882-62b784ef86ad"
    "StreetViewMetadataPerDayPerProject"     = "1bee07dc-b140-4fe1-98a8-fe60fe3f3c43"
  }

  to = module.apps.google_cloud_quotas_quota_preference.openguessr_maps_daily[each.key]
  id = "projects/firebase-cloud-491613/locations/global/quotaPreferences/${each.value}"
}

import {
  to = module.apps.google_cloud_quotas_quota_preference.openguessr_street_view_images_daily
  id = "projects/firebase-cloud-491613/locations/global/quotaPreferences/66b0a199-9639-4747-b675-883529cf0dd3"
}

import {
  to = module.apps.google_apikeys_key.firebase_browser
  id = "projects/firebase-cloud-491613/locations/global/keys/d6053421-b9a7-4ff7-8e3d-68d1e83d6fc4"
}
