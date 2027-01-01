# ─────────────────────────────────────────────────────────────
# Hooklab Outputs
# ─────────────────────────────────────────────────────────────
output "hooklab_wif_provider" {
  description = "WIF_PROVIDER for webhook repo GitHub secrets"
  value       = module.hooklab_identity.wif_provider
}

output "hooklab_gcp_sa_email" {
  description = "GCP_SA_EMAIL for webhook repo GitHub secrets"
  value       = module.hooklab_identity.ci_cd_sa_email
}

output "hooklab_cloud_run_url" {
  description = "Cloud Run service URL"
  value       = module.hooklab_cloud_run.service_url
}

output "hooklab_hosting_url" {
  description = "Firebase Hosting URL"
  value       = module.hooklab_hosting.site_url
}

output "hooklab_firestore_db" {
  description = "Firestore database name"
  value       = module.hooklab_firestore.database_name
}

# ── Azadi Outputs ───────────────────────────────────────────
output "azadi_wif_provider" {
  description = "WIF_PROVIDER for azadi repo GitHub secrets"
  value       = module.azadi_identity.wif_provider
}

output "azadi_gcp_sa_email" {
  description = "GCP_SA_EMAIL for azadi repo GitHub secrets"
  value       = module.azadi_identity.ci_cd_sa_email
}

output "azadi_cloud_run_url" {
  description = "Azadi Cloud Run service URL"
  value       = module.azadi_cloud_run.service_url
}

output "azadi_hosting_url" {
  description = "Azadi Firebase Hosting URL"
  value       = module.azadi_hosting.site_url
}

output "azadi_firestore_db" {
  description = "Azadi Firestore database name"
  value       = module.azadi_firestore.database_name
}

# ── Azadi Go Outputs ───────────────────────────────────────
output "azadi_go_wif_provider" {
  description = "WIF_PROVIDER for azadi-go repo GitHub secrets"
  value       = module.azadi_go_identity.wif_provider
}

output "azadi_go_gcp_sa_email" {
  description = "GCP_SA_EMAIL for azadi-go repo GitHub secrets"
  value       = module.azadi_go_identity.ci_cd_sa_email
}

output "azadi_go_cloud_run_url" {
  description = "Azadi Go Cloud Run service URL"
  value       = module.azadi_go_cloud_run.service_url
}

output "azadi_go_hosting_url" {
  description = "Azadi Go Firebase Hosting URL"
  value       = module.azadi_go_hosting.site_url
}

output "azadi_go_firestore_db" {
  description = "Azadi Go Firestore database name"
  value       = module.azadi_go_firestore.database_name
}

# ── Azadi Helidon Outputs ──────────────────────────────────
output "azadi_helidon_wif_provider" {
  description = "WIF_PROVIDER for azadi-helidon repo GitHub secrets"
  value       = module.azadi_helidon_identity.wif_provider
}

output "azadi_helidon_gcp_sa_email" {
  description = "GCP_SA_EMAIL for azadi-helidon repo GitHub secrets"
  value       = module.azadi_helidon_identity.ci_cd_sa_email
}

output "azadi_helidon_cloud_run_url" {
  description = "Azadi Helidon Cloud Run service URL"
  value       = module.azadi_helidon_cloud_run.service_url
}

output "azadi_helidon_hosting_url" {
  description = "Azadi Helidon Firebase Hosting URL"
  value       = module.azadi_helidon_hosting.site_url
}

output "azadi_helidon_firestore_db" {
  description = "Azadi Helidon Firestore database name"
  value       = module.azadi_helidon_firestore.database_name
}

output "azadi_helidon_custom_domain" {
  description = "Azadi Helidon custom domain"
  value       = google_firebase_hosting_custom_domain.azadi_helidon.custom_domain
}

output "azadi_helidon_required_dns" {
  description = "DNS records to add at Cloudflare for azadi-helidon.junaid.guru"
  value       = google_firebase_hosting_custom_domain.azadi_helidon.required_dns_updates
}

output "azadi_rust_wif_provider" {
  description = "WIF_PROVIDER for azadi-rust repo GitHub secrets"
  value       = module.azadi_rust_identity.wif_provider
}

output "azadi_rust_gcp_sa_email" {
  description = "GCP_SA_EMAIL for azadi-rust repo GitHub secrets"
  value       = module.azadi_rust_identity.ci_cd_sa_email
}

output "azadi_rust_required_dns" {
  description = "DNS records to add at Cloudflare for azadi-rust.junaid.guru"
  value       = google_firebase_hosting_custom_domain.azadi_rust.required_dns_updates
}

output "cdc_directory_wif_provider" {
  description = "WIF_PROVIDER for zig-cdc-directory repo GitHub secrets"
  value       = module.cdc_directory_identity.wif_provider
}

output "cdc_directory_gcp_sa_email" {
  description = "GCP_SA_EMAIL for zig-cdc-directory repo GitHub secrets"
  value       = module.cdc_directory_identity.ci_cd_sa_email
}

output "cdc_directory_cloud_run_url" {
  description = "Cloud Run service URL for the CDC directory"
  value       = module.cdc_directory_cloud_run.service_url
}

# ── Amazing Landing Outputs ─────────────────────────────────
output "amazing_landing_wif_provider" {
  description = "WIF_PROVIDER for amazing-landing repo GitHub secrets"
  value       = module.amazing_landing_identity.wif_provider
}

output "amazing_landing_gcp_sa_email" {
  description = "GCP_SA_EMAIL for amazing-landing repo GitHub secrets"
  value       = module.amazing_landing_identity.ci_cd_sa_email
}

output "amazing_landing_cloud_run_url" {
  description = "Amazing Landing Cloud Run service URL"
  value       = module.amazing_landing_cloud_run.service_url
}

output "amazing_landing_hosting_url" {
  description = "Amazing Landing Firebase Hosting URL"
  value       = module.amazing_landing_hosting.site_url
}

output "amazing_landing_firestore_db" {
  description = "Amazing Landing Firestore database name"
  value       = module.amazing_landing_firestore.database_name
}

# ── OpenGuessr Outputs ──────────────────────────────────────
output "openguessr_wif_provider" {
  description = "WIF_PROVIDER for openguessr repo GitHub secrets"
  value       = module.openguessr_identity.wif_provider
}

output "openguessr_gcp_sa_email" {
  description = "GCP_SA_EMAIL for openguessr repo GitHub secrets"
  value       = module.openguessr_identity.ci_cd_sa_email
}

output "openguessr_hosting_url" {
  description = "OpenGuessr Firebase Hosting URL"
  value       = module.openguessr_hosting.site_url
}

output "openguessr_rtdb_url" {
  description = "OpenGuessr Realtime Database URL"
  value       = "https://${google_firebase_database_instance.openguessr.instance_id}.${google_firebase_database_instance.openguessr.region}.firebasedatabase.app"
}

output "openguessr_maps_web_api_key" {
  description = "OpenGuessr referrer-restricted Maps Web API key (set as GitHub secret GOOGLE_MAPS_API_KEY)"
  value       = google_apikeys_key.openguessr_maps_web.key_string
  sensitive   = true
}
# ── amazingcar-2003 Outputs ─────────────────────────────────
output "amazingcar_2003_wif_provider" {
  description = "WIF_PROVIDER for amazingcar-2003 repo GitHub secrets"
  value       = module.amazingcar_2003_identity.wif_provider
}

output "amazingcar_2003_gcp_sa_email" {
  description = "GCP_SA_EMAIL for amazingcar-2003 repo GitHub secrets"
  value       = module.amazingcar_2003_identity.ci_cd_sa_email
}

output "amazingcar_2003_hosting_url" {
  description = "Firebase Hosting URL"
  value       = module.amazingcar_2003_hosting.site_url
}

output "amazingcar_2003_custom_domain" {
  description = "Custom domain for amazingcar-2003"
  value       = google_firebase_hosting_custom_domain.amazingcar_2003.custom_domain
}

output "amazingcar_2003_required_dns" {
  description = "DNS records required at the registrar to verify and serve the custom domain"
  value       = google_firebase_hosting_custom_domain.amazingcar_2003.required_dns_updates
}

# ── pakistan-2003 Outputs ───────────────────────────────────
output "pakistan_2003_wif_provider" {
  description = "WIF_PROVIDER for pakistan-2003 repo GitHub secrets"
  value       = module.pakistan_2003_identity.wif_provider
}

output "pakistan_2003_gcp_sa_email" {
  description = "GCP_SA_EMAIL for pakistan-2003 repo GitHub secrets"
  value       = module.pakistan_2003_identity.ci_cd_sa_email
}

output "pakistan_2003_hosting_url" {
  description = "Firebase Hosting URL"
  value       = module.pakistan_2003_hosting.site_url
}

output "pakistan_2003_custom_domain" {
  description = "Custom domain for pakistan-2003"
  value       = google_firebase_hosting_custom_domain.pakistan_2003.custom_domain
}

output "pakistan_2003_required_dns" {
  description = "DNS records required at the registrar to verify and serve the custom domain"
  value       = google_firebase_hosting_custom_domain.pakistan_2003.required_dns_updates
}

# ── thehighlands Outputs ────────────────────────────────────
output "thehighlands_wif_provider" {
  description = "WIF_PROVIDER for thehighlands repo GitHub secrets"
  value       = module.thehighlands_identity.wif_provider
}

output "thehighlands_gcp_sa_email" {
  description = "GCP_SA_EMAIL for thehighlands repo GitHub secrets"
  value       = module.thehighlands_identity.ci_cd_sa_email
}

output "thehighlands_hosting_url" {
  description = "Firebase Hosting URL"
  value       = module.thehighlands_hosting.site_url
}

output "thehighlands_custom_domain" {
  description = "Custom domain for thehighlands"
  value       = google_firebase_hosting_custom_domain.thehighlands.custom_domain
}

output "thehighlands_required_dns" {
  description = "DNS records required at the registrar to verify and serve the custom domain"
  value       = google_firebase_hosting_custom_domain.thehighlands.required_dns_updates
}

# ── crea8ivedesign Outputs ──────────────────────────────────
output "crea8ivedesign_wif_provider" {
  description = "WIF_PROVIDER for crea8ivedesign repo GitHub secrets"
  value       = module.crea8ivedesign_identity.wif_provider
}

output "crea8ivedesign_gcp_sa_email" {
  description = "GCP_SA_EMAIL for crea8ivedesign repo GitHub secrets"
  value       = module.crea8ivedesign_identity.ci_cd_sa_email
}

output "crea8ivedesign_hosting_url" {
  description = "Firebase Hosting URL"
  value       = module.crea8ivedesign_hosting.site_url
}

output "crea8ivedesign_custom_domain" {
  description = "Custom domain for crea8ivedesign"
  value       = google_firebase_hosting_custom_domain.crea8ivedesign.custom_domain
}

output "crea8ivedesign_required_dns" {
  description = "DNS records required at the registrar to verify and serve the custom domain"
  value       = google_firebase_hosting_custom_domain.crea8ivedesign.required_dns_updates
}

# ── shehryar Outputs ────────────────────────────────────────
output "shehryar_wif_provider" {
  description = "WIF_PROVIDER for shehryar repo GitHub secrets"
  value       = module.shehryar_identity.wif_provider
}

output "shehryar_gcp_sa_email" {
  description = "GCP_SA_EMAIL for shehryar repo GitHub secrets"
  value       = module.shehryar_identity.ci_cd_sa_email
}

output "shehryar_hosting_url" {
  description = "Firebase Hosting URL"
  value       = module.shehryar_hosting.site_url
}

output "shehryar_custom_domain" {
  description = "Custom domain for shehryar"
  value       = google_firebase_hosting_custom_domain.shehryar.custom_domain
}

output "shehryar_required_dns" {
  description = "DNS records required at the registrar to verify and serve the custom domain"
  value       = google_firebase_hosting_custom_domain.shehryar.required_dns_updates
}

output "shehryar_api_url" {
  description = "Cloud Run URL for the shehryar chatapp backend"
  value       = google_cloud_run_v2_service.shehryar_api.uri
}

# ── Mocktail Outputs ────────────────────────────────────────
output "mocktail_wif_provider" {
  description = "WIF_PROVIDER for mocktail repo GitHub secrets"
  value       = module.mocktail_identity.wif_provider
}

output "mocktail_gcp_sa_email" {
  description = "GCP_SA_EMAIL for mocktail repo GitHub secrets"
  value       = module.mocktail_identity.ci_cd_sa_email
}

output "mocktail_runtime_sa_email" {
  description = "Mocktail runtime service account"
  value       = module.mocktail_identity.runtime_sa_email
}

output "mocktail_cloud_run_url" {
  description = "Cloud Run URL for the Zig collab service"
  value       = google_cloud_run_v2_service.mocktail.uri
}

output "mocktail_email_auth_url" {
  description = "Cloud Run URL for the Deno email-auth/AI service"
  value       = module.mocktail_email_auth_cloud_run.service_url
}

output "mocktail_hosting_url" {
  description = "Firebase Hosting URL"
  value       = module.mocktail_hosting.site_url
}

output "mocktail_firestore_db" {
  description = "Firestore database name"
  value       = module.mocktail_firestore.database_name
}

output "mocktail_custom_domain" {
  description = "Custom domain for mocktail"
  value       = google_firebase_hosting_custom_domain.mocktail.custom_domain
}

output "mocktail_required_dns" {
  description = "DNS records required at the registrar to verify and serve the custom domain"
  value       = google_firebase_hosting_custom_domain.mocktail.required_dns_updates
}

# ── Personal Site 2026 Outputs ──────────────────────────────
output "personal_site_2026_wif_provider" {
  description = "WIF_PROVIDER for personal-site-2026 repo GitHub secrets"
  value       = module.personal_site_identity.wif_provider
}

output "personal_site_2026_gcp_sa_email" {
  description = "GCP_SA_EMAIL for personal-site-2026 repo GitHub secrets"
  value       = module.personal_site_identity.ci_cd_sa_email
}

output "personal_site_2026_cloud_run_url" {
  description = "Cloud Run service URL"
  value       = module.personal_site_cloud_run.service_url
}

output "personal_site_2026_hosting_url" {
  description = "Firebase Hosting URL"
  value       = module.personal_site_hosting.site_url
}

output "personal_site_2026_custom_domains" {
  description = "Custom domains for personal-site-2026 (apex serves, www redirects)"
  value = {
    apex = google_firebase_hosting_custom_domain.personal_site_apex.custom_domain
    www  = google_firebase_hosting_custom_domain.personal_site_www.custom_domain
  }
}

output "personal_site_2026_required_dns" {
  description = "DNS records to add at the registrar for junaid.guru and www.junaid.guru"
  value = {
    apex = google_firebase_hosting_custom_domain.personal_site_apex.required_dns_updates
    www  = google_firebase_hosting_custom_domain.personal_site_www.required_dns_updates
  }
}

output "wordpress_sample_wif_provider" {
  description = "WIF_PROVIDER for wordpress-sample repo GitHub secrets"
  value       = module.wordpress_sample_identity.wif_provider
}

output "wordpress_sample_gcp_sa_email" {
  description = "GCP_SA_EMAIL for wordpress-sample repo GitHub secrets"
  value       = module.wordpress_sample_identity.ci_cd_sa_email
}

output "wordpress_sample_cloud_run_url" {
  description = "Cloud Run URL for wordpress-sample"
  value       = google_cloud_run_v2_service.wordpress_sample.uri
}

output "careerpost_wif_provider" {
  description = "WIF_PROVIDER for careerpost repo GitHub secrets"
  value       = module.careerpost_identity.wif_provider
}

output "careerpost_gcp_sa_email" {
  description = "GCP_SA_EMAIL for careerpost repo GitHub secrets"
  value       = module.careerpost_identity.ci_cd_sa_email
}

output "careerpost_hosting_url" {
  description = "Firebase Hosting URL"
  value       = module.careerpost_hosting.site_url
}

output "careerpost_custom_domain" {
  description = "Custom domain for careerpost"
  value       = google_firebase_hosting_custom_domain.careerpost.custom_domain
}

output "careerpost_required_dns" {
  description = "DNS records required at the registrar to verify and serve the custom domain"
  value       = google_firebase_hosting_custom_domain.careerpost.required_dns_updates
}

output "careerpost_cloud_run_url" {
  description = "Cloud Run URL for the careerpost PHP backend"
  value       = google_cloud_run_v2_service.careerpost.uri
}

output "photobank_wif_provider" {
  description = "WIF_PROVIDER for photobank repo GitHub secrets"
  value       = module.photobank_identity.wif_provider
}

output "photobank_gcp_sa_email" {
  description = "GCP_SA_EMAIL for photobank repo GitHub secrets"
  value       = module.photobank_identity.ci_cd_sa_email
}

output "photobank_hosting_url" {
  description = "Firebase Hosting URL"
  value       = module.photobank_hosting.site_url
}

output "photobank_custom_domain" {
  description = "Custom domain for photobank"
  value       = google_firebase_hosting_custom_domain.photobank.custom_domain
}

output "photobank_required_dns" {
  description = "DNS records required at the registrar to verify and serve the custom domain"
  value       = google_firebase_hosting_custom_domain.photobank.required_dns_updates
}

output "photobank_cloud_run_url" {
  description = "Cloud Run URL for the photobank PHP backend"
  value       = google_cloud_run_v2_service.photobank.uri
}

output "photobank_uploads_bucket" {
  description = "Bucket mounted at /var/www/html/uploads"
  value       = google_storage_bucket.photobank_uploads.name
}

# ── Parley Outputs ──────────────────────────────────────────
output "parley_wif_provider" {
  description = "WIF_PROVIDER for parley repo GitHub secrets"
  value       = module.parley.wif_provider
}

output "parley_gcp_sa_email" {
  description = "GCP_SA_EMAIL for parley repo GitHub secrets"
  value       = module.parley.ci_cd_sa_email
}

output "parley_cloud_run_url" {
  description = "Cloud Run URL for parley"
  value       = module.parley.service_url
}

output "parley_uploads_bucket" {
  description = "GCS bucket holding parley media uploads"
  value       = module.parley.uploads_bucket
}

# ── Outrun Outputs ──────────────────────────────────────────
output "outrun_wif_provider" {
  description = "WIF_PROVIDER for outrun repo GitHub secrets"
  value       = module.outrun_identity.wif_provider
}

output "outrun_gcp_sa_email" {
  description = "GCP_SA_EMAIL for outrun repo GitHub secrets"
  value       = module.outrun_identity.ci_cd_sa_email
}

output "outrun_hosting_url" {
  description = "Firebase Hosting URL for outrun"
  value       = module.outrun_hosting.site_url
}

output "parley_hosting_url" {
  description = "Firebase Hosting URL"
  value       = module.parley_hosting.site_url
}

output "parley_custom_domain" {
  description = "Custom domain for parley"
  value       = google_firebase_hosting_custom_domain.parley.custom_domain
}

output "parley_required_dns" {
  description = "DNS records required at the registrar to verify and serve the custom domain"
  value       = google_firebase_hosting_custom_domain.parley.required_dns_updates
}

# ── Wealth Outputs ──────────────────────────────────────────
output "wealth_wif_provider" {
  description = "WIF_PROVIDER for wealth repo GitHub secrets"
  value       = module.wealth.wif_provider
}

output "wealth_gcp_sa_email" {
  description = "GCP_SA_EMAIL for wealth repo GitHub secrets"
  value       = module.wealth.ci_cd_sa_email
}

output "wealth_cloud_run_url" {
  description = "Cloud Run URL for wealth"
  value       = module.wealth.service_url
}

output "wealth_uploads_bucket" {
  description = "GCS bucket holding wealth media uploads"
  value       = module.wealth.uploads_bucket
}

output "wealth_hosting_url" {
  description = "Firebase Hosting URL"
  value       = module.wealth_hosting.site_url
}

output "wealth_custom_domain" {
  description = "Custom domain for wealth"
  value       = google_firebase_hosting_custom_domain.wealth.custom_domain
}

output "wealth_required_dns" {
  description = "DNS records required at the registrar to verify and serve the custom domain"
  value       = google_firebase_hosting_custom_domain.wealth.required_dns_updates
}

# ── Academy Outputs ──────────────────────────────────────────
output "academy_wif_provider" {
  description = "WIF_PROVIDER for academy repo GitHub secrets"
  value       = module.academy.wif_provider
}

output "academy_gcp_sa_email" {
  description = "GCP_SA_EMAIL for academy repo GitHub secrets"
  value       = module.academy.ci_cd_sa_email
}

output "academy_cloud_run_url" {
  description = "Cloud Run URL for academy"
  value       = module.academy.service_url
}

output "academy_uploads_bucket" {
  description = "GCS bucket holding academy media uploads"
  value       = module.academy.uploads_bucket
}

output "academy_hosting_url" {
  description = "Firebase Hosting URL"
  value       = module.academy_hosting.site_url
}

output "academy_custom_domain" {
  description = "Custom domain for academy"
  value       = google_firebase_hosting_custom_domain.academy.custom_domain
}

output "academy_required_dns" {
  description = "DNS records required at the registrar to verify and serve the custom domain"
  value       = google_firebase_hosting_custom_domain.academy.required_dns_updates
}

# ── Halveron Outputs ──────────────────────────────────────────
output "halveron_wif_provider" {
  description = "WIF_PROVIDER for halveron repo GitHub secrets"
  value       = module.halveron.wif_provider
}

output "halveron_gcp_sa_email" {
  description = "GCP_SA_EMAIL for halveron repo GitHub secrets"
  value       = module.halveron.ci_cd_sa_email
}

output "halveron_cloud_run_url" {
  description = "Cloud Run URL for halveron"
  value       = module.halveron.service_url
}

output "halveron_uploads_bucket" {
  description = "GCS bucket holding halveron media uploads"
  value       = module.halveron.uploads_bucket
}

output "halveron_hosting_url" {
  description = "Firebase Hosting URL"
  value       = module.halveron_hosting.site_url
}

output "halveron_custom_domain" {
  description = "Custom domain for halveron"
  value       = google_firebase_hosting_custom_domain.halveron.custom_domain
}

output "halveron_required_dns" {
  description = "DNS records required at the registrar to verify and serve the custom domain"
  value       = google_firebase_hosting_custom_domain.halveron.required_dns_updates
}

# ── Boxes Outputs ──────────────────────────────────────────
output "boxes_wif_provider" {
  description = "WIF_PROVIDER for boxes repo GitHub secrets"
  value       = module.boxes.wif_provider
}

output "boxes_gcp_sa_email" {
  description = "GCP_SA_EMAIL for boxes repo GitHub secrets"
  value       = module.boxes.ci_cd_sa_email
}

output "boxes_cloud_run_url" {
  description = "Cloud Run URL for boxes"
  value       = module.boxes.service_url
}

output "boxes_uploads_bucket" {
  description = "GCS bucket holding boxes media uploads"
  value       = module.boxes.uploads_bucket
}

output "boxes_hosting_url" {
  description = "Firebase Hosting URL"
  value       = module.boxes_hosting.site_url
}

output "boxes_custom_domain" {
  description = "Custom domain for boxes"
  value       = google_firebase_hosting_custom_domain.boxes.custom_domain
}

output "boxes_required_dns" {
  description = "DNS records required at the registrar to verify and serve the custom domain"
  value       = google_firebase_hosting_custom_domain.boxes.required_dns_updates
}

# ── Legal Outputs ───────────────────────────────────────────
output "legal_wif_provider" {
  description = "WIF_PROVIDER for legal repo GitHub secrets"
  value       = module.legal.wif_provider
}

output "legal_gcp_sa_email" {
  description = "GCP_SA_EMAIL for legal repo GitHub secrets"
  value       = module.legal.ci_cd_sa_email
}

output "legal_cloud_run_url" {
  description = "Cloud Run URL for legal"
  value       = module.legal.service_url
}

output "legal_uploads_bucket" {
  description = "GCS bucket holding legal media uploads"
  value       = module.legal.uploads_bucket
}

output "legal_hosting_url" {
  description = "Firebase Hosting URL"
  value       = module.legal_hosting.site_url
}

output "legal_custom_domain" {
  description = "Custom domain for legal"
  value       = google_firebase_hosting_custom_domain.legal.custom_domain
}

output "legal_required_dns" {
  description = "DNS records required at the registrar to verify and serve the custom domain"
  value       = google_firebase_hosting_custom_domain.legal.required_dns_updates
}

# ── C2PA Demo Outputs ───────────────────────────────────────
output "c2pa_demo_wif_provider" {
  description = "WIF_PROVIDER for c2pa-demo repo GitHub secrets"
  value       = module.c2pa_demo_identity.wif_provider
}

output "c2pa_demo_gcp_sa_email" {
  description = "GCP_SA_EMAIL for c2pa-demo repo GitHub secrets"
  value       = module.c2pa_demo_identity.ci_cd_sa_email
}

output "c2pa_demo_cloud_run_url" {
  description = "C2PA Demo Cloud Run service URL"
  value       = module.c2pa_demo_cloud_run.service_url
}

output "c2pa_demo_hosting_url" {
  description = "C2PA Demo Firebase Hosting URL"
  value       = module.c2pa_demo_hosting.site_url
}

# ─────────────────────────────────────────────────────────────
# cms Outputs
# ─────────────────────────────────────────────────────────────
output "cms_wif_provider" {
  description = "WIF_PROVIDER for the cms repo GitHub secrets"
  value       = module.cms_identity.wif_provider
}

output "cms_gcp_sa_email" {
  description = "GCP_SA_EMAIL for the cms repo GitHub secrets"
  value       = module.cms_identity.ci_cd_sa_email
}

output "cms_cloud_run_url" {
  description = "Cloud Run service URL for cms"
  value       = google_cloud_run_v2_service.cms.uri
}

output "cms_uploads_bucket" {
  description = "Private GCS bucket holding cms original uploads"
  value       = google_storage_bucket.cms_uploads.name
}

output "cms_media_bucket" {
  description = "Public GCS bucket holding cms renditions"
  value       = google_storage_bucket.cms_media.name
}

output "cms_hosting_url" {
  description = "Firebase Hosting default URL for cms"
  value       = "https://${google_firebase_hosting_site.cms.site_id}.web.app"
}

output "cms_custom_domain" {
  description = "Custom domain for cms"
  value       = google_firebase_hosting_custom_domain.cms.custom_domain
}

output "cms_required_dns" {
  description = "DNS records required at the registrar to verify and serve the custom domain"
  value       = google_firebase_hosting_custom_domain.cms.required_dns_updates
}

output "flyvipcms_wif_provider" {
  description = "WIF_PROVIDER for flyvipcms repo GitHub secrets"
  value       = module.flyvipcms_identity.wif_provider
}

output "flyvipcms_gcp_sa_email" {
  description = "GCP_SA_EMAIL for flyvipcms repo GitHub secrets"
  value       = module.flyvipcms_identity.ci_cd_sa_email
}

output "flyvipcms_custom_domain" {
  description = "Custom domain for flyvipcms"
  value       = google_firebase_hosting_custom_domain.flyvipcms.custom_domain
}

output "flyvipcms_required_dns" {
  description = "DNS records required at the registrar to verify and serve the custom domain"
  value       = google_firebase_hosting_custom_domain.flyvipcms.required_dns_updates
}

output "flyvipcms_cloud_run_url" {
  description = "Cloud Run URL for flyvipcms"
  value       = google_cloud_run_v2_service.flyvipcms.uri
}

output "flyvipcms_net_wif_provider" {
  description = "WIF_PROVIDER for flyvipcms_net repo GitHub secrets"
  value       = module.flyvipcms_net_identity.wif_provider
}

output "flyvipcms_net_gcp_sa_email" {
  description = "GCP_SA_EMAIL for flyvipcms_net repo GitHub secrets"
  value       = module.flyvipcms_net_identity.ci_cd_sa_email
}

output "flyvipcms_net_custom_domain" {
  description = "Custom domain for flyvipcms-net"
  value       = google_firebase_hosting_custom_domain.flyvipcms_net.custom_domain
}

output "flyvipcms_net_required_dns" {
  description = "DNS records required at the registrar to verify and serve the custom domain"
  value       = google_firebase_hosting_custom_domain.flyvipcms_net.required_dns_updates
}

output "flyvipcms_net_cloud_run_url" {
  description = "Cloud Run URL for flyvipcms-net"
  value       = google_cloud_run_v2_service.flyvipcms_net.uri
}

output "airport_drupal_wif_provider" {
  description = "WIF_PROVIDER for airport-drupal repo GitHub secrets"
  value       = module.airport_drupal.wif_provider
}

output "airport_drupal_gcp_sa_email" {
  description = "GCP_SA_EMAIL for airport-drupal repo GitHub secrets"
  value       = module.airport_drupal.ci_cd_sa_email
}

output "airport_drupal_cloud_run_url" {
  description = "Cloud Run URL for airport-drupal"
  value       = module.airport_drupal.service_url
}

output "airport_drupal_files_bucket" {
  description = "GCS bucket mounted as airport-drupal public files"
  value       = module.airport_drupal.files_bucket
}

output "airport_drupal_hosting_url" {
  description = "Firebase Hosting URL"
  value       = module.airport_drupal_hosting.site_url
}

output "pxml_wif_provider" {
  description = "WIF_PROVIDER for pxml-website repo GitHub secrets"
  value       = module.pxml_identity.wif_provider
}

output "pxml_gcp_sa_email" {
  description = "GCP_SA_EMAIL for pxml-website repo GitHub secrets"
  value       = module.pxml_identity.ci_cd_sa_email
}

output "pxml_cloud_run_url" {
  description = "pxml playground Cloud Run service URL"
  value       = module.pxml_cloud_run.service_url
}

output "pxml_hosting_url" {
  description = "pxml Firebase Hosting URL"
  value       = module.pxml_hosting.site_url
}

output "personal_drive_wif_provider" {
  description = "WIF_PROVIDER for personal-drive repo GitHub secrets"
  value       = module.personal_drive_identity.wif_provider
}

output "personal_drive_gcp_sa_email" {
  description = "GCP_SA_EMAIL for personal-drive repo GitHub secrets"
  value       = module.personal_drive_identity.ci_cd_sa_email
}

# ── zig-directory Outputs ──────────────────────────────────
output "zig_directory_wif_provider" {
  description = "WIF_PROVIDER for zig-directory-cloudrun repo GitHub secrets"
  value       = module.zig_directory_identity.wif_provider
}

output "zig_directory_gcp_sa_email" {
  description = "GCP_SA_EMAIL for zig-directory-cloudrun repo GitHub secrets"
  value       = module.zig_directory_identity.ci_cd_sa_email
}

output "zig_directory_hosting_url" {
  description = "zig-directory Firebase Hosting URL"
  value       = module.zig_directory_hosting.site_url
}

output "zig_directory_custom_domain" {
  description = "Custom domain for zig-directory"
  value       = google_firebase_hosting_custom_domain.zig_directory.custom_domain
}

output "zig_directory_required_dns" {
  description = "DNS records required at the registrar to verify and serve the zig-directory custom domain"
  value       = google_firebase_hosting_custom_domain.zig_directory.required_dns_updates
}

output "zig_directory_web_url" {
  description = "zig-directory web front Cloud Run URL"
  value       = module.zig_directory_web.service_url
}

output "zig_directory_snapshots_bucket" {
  description = "Bucket holding the zig-directory snapshot generations"
  value       = google_storage_bucket.zig_directory_snapshots.name
}

# ─────────────────────────────────────────────────────────────
# player Outputs
# ─────────────────────────────────────────────────────────────
output "player_wif_provider" {
  description = "WIF_PROVIDER for the kids-player repo GitHub secrets"
  value       = module.player_identity.wif_provider
}

output "player_gcp_sa_email" {
  description = "GCP_SA_EMAIL for the kids-player repo GitHub secrets"
  value       = module.player_identity.ci_cd_sa_email
}

output "player_cloud_run_url" {
  description = "Cloud Run service URL for player"
  value       = google_cloud_run_v2_service.player.uri
}

output "player_data_bucket" {
  description = "GCS bucket holding the player video library"
  value       = google_storage_bucket.player_data.name
}

output "player_hosting_url" {
  description = "Firebase Hosting URL for player"
  value       = "https://${google_firebase_hosting_site.player.site_id}.web.app"
}

output "player_custom_domain" {
  description = "Custom domain for player"
  value       = google_firebase_hosting_custom_domain.player.custom_domain
}
