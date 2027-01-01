# ─────────────────────────────────────────────────────────────
# Shared Outputs
# ─────────────────────────────────────────────────────────────
output "project_id" {
  description = "GCP project ID"
  value       = var.project_id
}

output "project_number" {
  description = "GCP project number"
  value       = data.google_project.project.number
}

output "wif_pool_name" {
  description = "Workload Identity Pool full resource name"
  value       = module.wif_pool.pool_name
}

output "artifact_registry_url" {
  description = "Artifact Registry URL"
  value       = module.artifact_registry.url
}

# ─────────────────────────────────────────────────────────────
# Per-App Outputs (from apps module)
# ─────────────────────────────────────────────────────────────
output "hooklab_wif_provider" {
  description = "WIF_PROVIDER for webhook repo GitHub secrets"
  value       = module.apps.hooklab_wif_provider
}

output "hooklab_gcp_sa_email" {
  description = "GCP_SA_EMAIL for webhook repo GitHub secrets"
  value       = module.apps.hooklab_gcp_sa_email
}

output "hooklab_cloud_run_url" {
  description = "Cloud Run service URL"
  value       = module.apps.hooklab_cloud_run_url
}

output "hooklab_hosting_url" {
  description = "Firebase Hosting URL"
  value       = module.apps.hooklab_hosting_url
}

output "hooklab_firestore_db" {
  description = "Firestore database name"
  value       = module.apps.hooklab_firestore_db
}

# ── Azadi ────────────────────────────────────────────────────
output "azadi_wif_provider" {
  description = "WIF_PROVIDER for azadi repo GitHub secrets"
  value       = module.apps.azadi_wif_provider
}

output "azadi_gcp_sa_email" {
  description = "GCP_SA_EMAIL for azadi repo GitHub secrets"
  value       = module.apps.azadi_gcp_sa_email
}

output "azadi_cloud_run_url" {
  description = "Azadi Cloud Run service URL"
  value       = module.apps.azadi_cloud_run_url
}

output "azadi_hosting_url" {
  description = "Azadi Firebase Hosting URL"
  value       = module.apps.azadi_hosting_url
}

output "azadi_firestore_db" {
  description = "Azadi Firestore database name"
  value       = module.apps.azadi_firestore_db
}

# ── Azadi Go ────────────────────────────────────────────────
output "azadi_go_wif_provider" {
  description = "WIF_PROVIDER for azadi-go repo GitHub secrets"
  value       = module.apps.azadi_go_wif_provider
}

output "azadi_go_gcp_sa_email" {
  description = "GCP_SA_EMAIL for azadi-go repo GitHub secrets"
  value       = module.apps.azadi_go_gcp_sa_email
}

output "azadi_go_cloud_run_url" {
  description = "Azadi Go Cloud Run service URL"
  value       = module.apps.azadi_go_cloud_run_url
}

output "azadi_go_hosting_url" {
  description = "Azadi Go Firebase Hosting URL"
  value       = module.apps.azadi_go_hosting_url
}

output "azadi_go_firestore_db" {
  description = "Azadi Go Firestore database name"
  value       = module.apps.azadi_go_firestore_db
}

# ── Azadi Helidon ───────────────────────────────────────────
output "azadi_helidon_wif_provider" {
  description = "WIF_PROVIDER for azadi-helidon repo GitHub secrets"
  value       = module.apps.azadi_helidon_wif_provider
}

output "azadi_helidon_gcp_sa_email" {
  description = "GCP_SA_EMAIL for azadi-helidon repo GitHub secrets"
  value       = module.apps.azadi_helidon_gcp_sa_email
}

output "azadi_helidon_cloud_run_url" {
  description = "Azadi Helidon Cloud Run service URL"
  value       = module.apps.azadi_helidon_cloud_run_url
}

output "azadi_helidon_hosting_url" {
  description = "Azadi Helidon Firebase Hosting URL"
  value       = module.apps.azadi_helidon_hosting_url
}

output "azadi_helidon_firestore_db" {
  description = "Azadi Helidon Firestore database name"
  value       = module.apps.azadi_helidon_firestore_db
}

output "azadi_helidon_custom_domain" {
  description = "Azadi Helidon custom domain"
  value       = module.apps.azadi_helidon_custom_domain
}

output "azadi_helidon_required_dns" {
  description = "DNS records to add at Cloudflare for azadi-helidon.junaid.guru"
  value       = module.apps.azadi_helidon_required_dns
}

output "azadi_rust_wif_provider" {
  description = "WIF_PROVIDER for azadi-rust repo GitHub secrets"
  value       = module.apps.azadi_rust_wif_provider
}

output "azadi_rust_gcp_sa_email" {
  description = "GCP_SA_EMAIL for azadi-rust repo GitHub secrets"
  value       = module.apps.azadi_rust_gcp_sa_email
}

output "azadi_rust_required_dns" {
  description = "DNS records to add at Cloudflare for azadi-rust.junaid.guru"
  value       = module.apps.azadi_rust_required_dns
}

output "cdc_directory_wif_provider" {
  description = "WIF_PROVIDER for zig-cdc-directory repo GitHub secrets"
  value       = module.apps.cdc_directory_wif_provider
}

output "cdc_directory_gcp_sa_email" {
  description = "GCP_SA_EMAIL for zig-cdc-directory repo GitHub secrets"
  value       = module.apps.cdc_directory_gcp_sa_email
}

output "cdc_directory_cloud_run_url" {
  description = "Cloud Run service URL for the CDC directory"
  value       = module.apps.cdc_directory_cloud_run_url
}

# ── Amazing Landing ─────────────────────────────────────────
output "amazing_landing_wif_provider" {
  description = "WIF_PROVIDER for amazing-landing repo GitHub secrets"
  value       = module.apps.amazing_landing_wif_provider
}

output "amazing_landing_gcp_sa_email" {
  description = "GCP_SA_EMAIL for amazing-landing repo GitHub secrets"
  value       = module.apps.amazing_landing_gcp_sa_email
}

output "amazing_landing_cloud_run_url" {
  description = "Amazing Landing Cloud Run service URL"
  value       = module.apps.amazing_landing_cloud_run_url
}

output "amazing_landing_hosting_url" {
  description = "Amazing Landing Firebase Hosting URL"
  value       = module.apps.amazing_landing_hosting_url
}

output "amazing_landing_firestore_db" {
  description = "Amazing Landing Firestore database name"
  value       = module.apps.amazing_landing_firestore_db
}

# ── C2PA Demo ───────────────────────────────────────────────
output "c2pa_demo_wif_provider" {
  description = "WIF_PROVIDER for c2pa-demo repo GitHub secrets"
  value       = module.apps.c2pa_demo_wif_provider
}

output "c2pa_demo_gcp_sa_email" {
  description = "GCP_SA_EMAIL for c2pa-demo repo GitHub secrets"
  value       = module.apps.c2pa_demo_gcp_sa_email
}

output "c2pa_demo_cloud_run_url" {
  description = "C2PA Demo Cloud Run service URL"
  value       = module.apps.c2pa_demo_cloud_run_url
}

output "c2pa_demo_hosting_url" {
  description = "C2PA Demo Firebase Hosting URL"
  value       = module.apps.c2pa_demo_hosting_url
}

# ── OpenGuessr ──────────────────────────────────────────────
output "openguessr_wif_provider" {
  description = "WIF_PROVIDER for openguessr repo GitHub secrets"
  value       = module.apps.openguessr_wif_provider
}

output "openguessr_gcp_sa_email" {
  description = "GCP_SA_EMAIL for openguessr repo GitHub secrets"
  value       = module.apps.openguessr_gcp_sa_email
}

output "openguessr_hosting_url" {
  description = "OpenGuessr Firebase Hosting URL"
  value       = module.apps.openguessr_hosting_url
}
# ── amazingcar-2003 ─────────────────────────────────────────
output "amazingcar_2003_wif_provider" {
  description = "WIF_PROVIDER for amazingcar-2003 repo GitHub secrets"
  value       = module.apps.amazingcar_2003_wif_provider
}

output "amazingcar_2003_gcp_sa_email" {
  description = "GCP_SA_EMAIL for amazingcar-2003 repo GitHub secrets"
  value       = module.apps.amazingcar_2003_gcp_sa_email
}

output "amazingcar_2003_hosting_url" {
  description = "amazingcar-2003 Firebase Hosting URL"
  value       = module.apps.amazingcar_2003_hosting_url
}

output "amazingcar_2003_custom_domain" {
  description = "amazingcar-2003 custom domain"
  value       = module.apps.amazingcar_2003_custom_domain
}

output "amazingcar_2003_required_dns" {
  description = "DNS records required at the registrar to verify and serve the amazingcar-2003 custom domain"
  value       = module.apps.amazingcar_2003_required_dns
}

# ── pakistan-2003 ───────────────────────────────────────────
output "pakistan_2003_wif_provider" {
  description = "WIF_PROVIDER for pakistan-2003 repo GitHub secrets"
  value       = module.apps.pakistan_2003_wif_provider
}

output "pakistan_2003_gcp_sa_email" {
  description = "GCP_SA_EMAIL for pakistan-2003 repo GitHub secrets"
  value       = module.apps.pakistan_2003_gcp_sa_email
}

output "pakistan_2003_hosting_url" {
  description = "pakistan-2003 Firebase Hosting URL"
  value       = module.apps.pakistan_2003_hosting_url
}

output "pakistan_2003_custom_domain" {
  description = "pakistan-2003 custom domain"
  value       = module.apps.pakistan_2003_custom_domain
}

output "pakistan_2003_required_dns" {
  description = "DNS records required at the registrar to verify and serve the pakistan-2003 custom domain"
  value       = module.apps.pakistan_2003_required_dns
}

# ── thehighlands ────────────────────────────────────────────
output "thehighlands_wif_provider" {
  description = "WIF_PROVIDER for thehighlands repo GitHub secrets"
  value       = module.apps.thehighlands_wif_provider
}

output "thehighlands_gcp_sa_email" {
  description = "GCP_SA_EMAIL for thehighlands repo GitHub secrets"
  value       = module.apps.thehighlands_gcp_sa_email
}

output "thehighlands_hosting_url" {
  description = "thehighlands Firebase Hosting URL"
  value       = module.apps.thehighlands_hosting_url
}

output "thehighlands_custom_domain" {
  description = "thehighlands custom domain"
  value       = module.apps.thehighlands_custom_domain
}

output "thehighlands_required_dns" {
  description = "DNS records required at the registrar to verify and serve the thehighlands custom domain"
  value       = module.apps.thehighlands_required_dns
}

# ── crea8ivedesign ──────────────────────────────────────────
output "crea8ivedesign_wif_provider" {
  description = "WIF_PROVIDER for crea8ivedesign repo GitHub secrets"
  value       = module.apps.crea8ivedesign_wif_provider
}

output "crea8ivedesign_gcp_sa_email" {
  description = "GCP_SA_EMAIL for crea8ivedesign repo GitHub secrets"
  value       = module.apps.crea8ivedesign_gcp_sa_email
}

output "crea8ivedesign_hosting_url" {
  description = "crea8ivedesign Firebase Hosting URL"
  value       = module.apps.crea8ivedesign_hosting_url
}

output "crea8ivedesign_custom_domain" {
  description = "crea8ivedesign custom domain"
  value       = module.apps.crea8ivedesign_custom_domain
}

output "crea8ivedesign_required_dns" {
  description = "DNS records required at the registrar to verify and serve the crea8ivedesign custom domain"
  value       = module.apps.crea8ivedesign_required_dns
}

# ── shehryar ────────────────────────────────────────────────
output "shehryar_wif_provider" {
  description = "WIF_PROVIDER for shehryar repo GitHub secrets"
  value       = module.apps.shehryar_wif_provider
}

output "shehryar_gcp_sa_email" {
  description = "GCP_SA_EMAIL for shehryar repo GitHub secrets"
  value       = module.apps.shehryar_gcp_sa_email
}

output "shehryar_hosting_url" {
  description = "shehryar Firebase Hosting URL"
  value       = module.apps.shehryar_hosting_url
}

output "shehryar_custom_domain" {
  description = "shehryar custom domain"
  value       = module.apps.shehryar_custom_domain
}

output "shehryar_required_dns" {
  description = "DNS records required at the registrar to verify and serve the shehryar custom domain"
  value       = module.apps.shehryar_required_dns
}

output "shehryar_api_url" {
  description = "shehryar Cloud Run API URL"
  value       = module.apps.shehryar_api_url
}

# ── mocktail ────────────────────────────────────────────────
output "mocktail_wif_provider" {
  description = "WIF_PROVIDER for mocktail repo GitHub secrets"
  value       = module.apps.mocktail_wif_provider
}

output "mocktail_gcp_sa_email" {
  description = "GCP_SA_EMAIL for mocktail repo GitHub secrets"
  value       = module.apps.mocktail_gcp_sa_email
}

output "mocktail_runtime_sa_email" {
  description = "mocktail runtime service account"
  value       = module.apps.mocktail_runtime_sa_email
}

output "mocktail_cloud_run_url" {
  description = "mocktail (Zig collab) Cloud Run URL"
  value       = module.apps.mocktail_cloud_run_url
}

output "mocktail_email_auth_url" {
  description = "mocktail-email-auth (Deno) Cloud Run URL"
  value       = module.apps.mocktail_email_auth_url
}

output "mocktail_hosting_url" {
  description = "mocktail Firebase Hosting URL"
  value       = module.apps.mocktail_hosting_url
}

output "mocktail_firestore_db" {
  description = "mocktail Firestore database name"
  value       = module.apps.mocktail_firestore_db
}

output "mocktail_custom_domain" {
  description = "mocktail custom domain"
  value       = module.apps.mocktail_custom_domain
}

output "mocktail_required_dns" {
  description = "DNS records required at the registrar to verify and serve the mocktail custom domain"
  value       = module.apps.mocktail_required_dns
}

# ── personal-site-2026 ──────────────────────────────────────
output "personal_site_2026_wif_provider" {
  description = "WIF_PROVIDER for personal-site-2026 repo GitHub secrets"
  value       = module.apps.personal_site_2026_wif_provider
}

output "personal_site_2026_gcp_sa_email" {
  description = "GCP_SA_EMAIL for personal-site-2026 repo GitHub secrets"
  value       = module.apps.personal_site_2026_gcp_sa_email
}

output "personal_site_2026_cloud_run_url" {
  description = "personal-site-2026 Cloud Run URL"
  value       = module.apps.personal_site_2026_cloud_run_url
}

output "personal_site_2026_hosting_url" {
  description = "personal-site-2026 Firebase Hosting URL"
  value       = module.apps.personal_site_2026_hosting_url
}

output "personal_site_2026_custom_domains" {
  description = "personal-site-2026 custom domains (apex serves, www redirects)"
  value       = module.apps.personal_site_2026_custom_domains
}

output "personal_site_2026_required_dns" {
  description = "DNS records to add at the registrar for junaid.guru and www.junaid.guru"
  value       = module.apps.personal_site_2026_required_dns
}

output "wordpress_sample_wif_provider" {
  description = "WIF_PROVIDER for wordpress-sample repo GitHub secrets"
  value       = module.apps.wordpress_sample_wif_provider
}

output "wordpress_sample_gcp_sa_email" {
  description = "GCP_SA_EMAIL for wordpress-sample repo GitHub secrets"
  value       = module.apps.wordpress_sample_gcp_sa_email
}

output "wordpress_sample_cloud_run_url" {
  description = "wordpress-sample Cloud Run URL"
  value       = module.apps.wordpress_sample_cloud_run_url
}

output "careerpost_wif_provider" {
  description = "WIF_PROVIDER for careerpost repo GitHub secrets"
  value       = module.apps.careerpost_wif_provider
}

output "careerpost_gcp_sa_email" {
  description = "GCP_SA_EMAIL for careerpost repo GitHub secrets"
  value       = module.apps.careerpost_gcp_sa_email
}

output "careerpost_hosting_url" {
  description = "careerpost Firebase Hosting URL"
  value       = module.apps.careerpost_hosting_url
}

output "careerpost_custom_domain" {
  description = "careerpost custom domain"
  value       = module.apps.careerpost_custom_domain
}

output "careerpost_required_dns" {
  description = "DNS records required at the registrar to verify and serve the careerpost custom domain"
  value       = module.apps.careerpost_required_dns
}

output "careerpost_cloud_run_url" {
  description = "careerpost Cloud Run URL"
  value       = module.apps.careerpost_cloud_run_url
}

output "photobank_wif_provider" {
  description = "WIF_PROVIDER for photobank repo GitHub secrets"
  value       = module.apps.photobank_wif_provider
}

output "photobank_gcp_sa_email" {
  description = "GCP_SA_EMAIL for photobank repo GitHub secrets"
  value       = module.apps.photobank_gcp_sa_email
}

output "photobank_hosting_url" {
  description = "Firebase Hosting URL"
  value       = module.apps.photobank_hosting_url
}

output "photobank_custom_domain" {
  description = "Custom domain for photobank"
  value       = module.apps.photobank_custom_domain
}

output "photobank_required_dns" {
  description = "DNS records required at the registrar to verify and serve the custom domain"
  value       = module.apps.photobank_required_dns
}

output "photobank_cloud_run_url" {
  description = "Cloud Run URL for the photobank PHP backend"
  value       = module.apps.photobank_cloud_run_url
}

output "photobank_uploads_bucket" {
  description = "Bucket mounted at /var/www/html/uploads"
  value       = module.apps.photobank_uploads_bucket
}

output "parley_wif_provider" {
  description = "WIF_PROVIDER for parley repo GitHub secrets"
  value       = module.apps.parley_wif_provider
}

output "parley_gcp_sa_email" {
  description = "GCP_SA_EMAIL for parley repo GitHub secrets"
  value       = module.apps.parley_gcp_sa_email
}

output "parley_cloud_run_url" {
  description = "Cloud Run URL for parley"
  value       = module.apps.parley_cloud_run_url
}

output "parley_uploads_bucket" {
  description = "GCS bucket holding parley media uploads"
  value       = module.apps.parley_uploads_bucket
}

output "outrun_wif_provider" {
  description = "WIF_PROVIDER for outrun repo GitHub secrets"
  value       = module.apps.outrun_wif_provider
}

output "outrun_gcp_sa_email" {
  description = "GCP_SA_EMAIL for outrun repo GitHub secrets"
  value       = module.apps.outrun_gcp_sa_email
}

output "outrun_hosting_url" {
  description = "Firebase Hosting URL for outrun"
  value       = module.apps.outrun_hosting_url
}

output "parley_hosting_url" {
  description = "Firebase Hosting URL"
  value       = module.apps.parley_hosting_url
}

output "parley_custom_domain" {
  description = "Custom domain for parley"
  value       = module.apps.parley_custom_domain
}

output "parley_required_dns" {
  description = "DNS records required at the registrar to verify and serve the custom domain"
  value       = module.apps.parley_required_dns
}

output "wealth_wif_provider" {
  description = "WIF_PROVIDER for wealth repo GitHub secrets"
  value       = module.apps.wealth_wif_provider
}

output "wealth_gcp_sa_email" {
  description = "GCP_SA_EMAIL for wealth repo GitHub secrets"
  value       = module.apps.wealth_gcp_sa_email
}

output "wealth_cloud_run_url" {
  description = "Cloud Run URL for wealth"
  value       = module.apps.wealth_cloud_run_url
}

output "wealth_uploads_bucket" {
  description = "GCS bucket holding wealth media uploads"
  value       = module.apps.wealth_uploads_bucket
}

output "wealth_hosting_url" {
  description = "Firebase Hosting URL"
  value       = module.apps.wealth_hosting_url
}

output "wealth_custom_domain" {
  description = "Custom domain for wealth"
  value       = module.apps.wealth_custom_domain
}

output "wealth_required_dns" {
  description = "DNS records required at the registrar to verify and serve the custom domain"
  value       = module.apps.wealth_required_dns
}

output "academy_wif_provider" {
  description = "WIF_PROVIDER for academy repo GitHub secrets"
  value       = module.apps.academy_wif_provider
}

output "academy_gcp_sa_email" {
  description = "GCP_SA_EMAIL for academy repo GitHub secrets"
  value       = module.apps.academy_gcp_sa_email
}

output "academy_cloud_run_url" {
  description = "Cloud Run URL for academy"
  value       = module.apps.academy_cloud_run_url
}

output "academy_uploads_bucket" {
  description = "GCS bucket holding academy media uploads"
  value       = module.apps.academy_uploads_bucket
}

output "academy_hosting_url" {
  description = "Firebase Hosting URL"
  value       = module.apps.academy_hosting_url
}

output "academy_custom_domain" {
  description = "Custom domain for academy"
  value       = module.apps.academy_custom_domain
}

output "academy_required_dns" {
  description = "DNS records required at the registrar to verify and serve the custom domain"
  value       = module.apps.academy_required_dns
}

output "halveron_wif_provider" {
  description = "WIF_PROVIDER for halveron repo GitHub secrets"
  value       = module.apps.halveron_wif_provider
}

output "halveron_gcp_sa_email" {
  description = "GCP_SA_EMAIL for halveron repo GitHub secrets"
  value       = module.apps.halveron_gcp_sa_email
}

output "halveron_cloud_run_url" {
  description = "Cloud Run URL for halveron"
  value       = module.apps.halveron_cloud_run_url
}

output "halveron_uploads_bucket" {
  description = "GCS bucket holding halveron media uploads"
  value       = module.apps.halveron_uploads_bucket
}

output "halveron_hosting_url" {
  description = "Firebase Hosting URL"
  value       = module.apps.halveron_hosting_url
}

output "halveron_custom_domain" {
  description = "Custom domain for halveron"
  value       = module.apps.halveron_custom_domain
}

output "halveron_required_dns" {
  description = "DNS records required at the registrar to verify and serve the custom domain"
  value       = module.apps.halveron_required_dns
}

output "boxes_wif_provider" {
  description = "WIF_PROVIDER for boxes repo GitHub secrets"
  value       = module.apps.boxes_wif_provider
}

output "boxes_gcp_sa_email" {
  description = "GCP_SA_EMAIL for boxes repo GitHub secrets"
  value       = module.apps.boxes_gcp_sa_email
}

output "boxes_cloud_run_url" {
  description = "Cloud Run URL for boxes"
  value       = module.apps.boxes_cloud_run_url
}

output "boxes_uploads_bucket" {
  description = "GCS bucket holding boxes media uploads"
  value       = module.apps.boxes_uploads_bucket
}

output "boxes_hosting_url" {
  description = "Firebase Hosting URL"
  value       = module.apps.boxes_hosting_url
}

output "boxes_custom_domain" {
  description = "Custom domain for boxes"
  value       = module.apps.boxes_custom_domain
}

output "boxes_required_dns" {
  description = "DNS records required at the registrar to verify and serve the custom domain"
  value       = module.apps.boxes_required_dns
}

output "legal_wif_provider" {
  description = "WIF_PROVIDER for legal repo GitHub secrets"
  value       = module.apps.legal_wif_provider
}

output "legal_gcp_sa_email" {
  description = "GCP_SA_EMAIL for legal repo GitHub secrets"
  value       = module.apps.legal_gcp_sa_email
}

output "legal_cloud_run_url" {
  description = "Cloud Run URL for legal"
  value       = module.apps.legal_cloud_run_url
}

output "legal_uploads_bucket" {
  description = "GCS bucket holding legal media uploads"
  value       = module.apps.legal_uploads_bucket
}

output "legal_hosting_url" {
  description = "Firebase Hosting URL"
  value       = module.apps.legal_hosting_url
}

output "legal_custom_domain" {
  description = "Custom domain for legal"
  value       = module.apps.legal_custom_domain
}

output "legal_required_dns" {
  description = "DNS records required at the registrar to verify and serve the custom domain"
  value       = module.apps.legal_required_dns
}

output "flyvipcms_wif_provider" {
  description = "WIF_PROVIDER for flyvipcms repo GitHub secrets"
  value       = module.apps.flyvipcms_wif_provider
}

output "flyvipcms_gcp_sa_email" {
  description = "GCP_SA_EMAIL for flyvipcms repo GitHub secrets"
  value       = module.apps.flyvipcms_gcp_sa_email
}

output "flyvipcms_custom_domain" {
  description = "Custom domain for flyvipcms"
  value       = module.apps.flyvipcms_custom_domain
}

output "flyvipcms_required_dns" {
  description = "DNS records required at the registrar to verify and serve the custom domain"
  value       = module.apps.flyvipcms_required_dns
}

output "flyvipcms_cloud_run_url" {
  description = "Cloud Run URL for flyvipcms"
  value       = module.apps.flyvipcms_cloud_run_url
}

output "flyvipcms_net_wif_provider" {
  description = "WIF_PROVIDER for flyvipcms_net repo GitHub secrets"
  value       = module.apps.flyvipcms_net_wif_provider
}

output "flyvipcms_net_gcp_sa_email" {
  description = "GCP_SA_EMAIL for flyvipcms_net repo GitHub secrets"
  value       = module.apps.flyvipcms_net_gcp_sa_email
}

output "flyvipcms_net_custom_domain" {
  description = "Custom domain for flyvipcms-net"
  value       = module.apps.flyvipcms_net_custom_domain
}

output "flyvipcms_net_required_dns" {
  description = "DNS records required at the registrar to verify and serve the custom domain"
  value       = module.apps.flyvipcms_net_required_dns
}

output "flyvipcms_net_cloud_run_url" {
  description = "Cloud Run URL for flyvipcms-net"
  value       = module.apps.flyvipcms_net_cloud_run_url
}

output "airport_drupal_wif_provider" {
  description = "WIF_PROVIDER for airport-drupal repo GitHub secrets"
  value       = module.apps.airport_drupal_wif_provider
}

output "airport_drupal_gcp_sa_email" {
  description = "GCP_SA_EMAIL for airport-drupal repo GitHub secrets"
  value       = module.apps.airport_drupal_gcp_sa_email
}

output "airport_drupal_cloud_run_url" {
  description = "Cloud Run URL for airport-drupal"
  value       = module.apps.airport_drupal_cloud_run_url
}

output "airport_drupal_files_bucket" {
  description = "GCS bucket mounted as airport-drupal public files"
  value       = module.apps.airport_drupal_files_bucket
}

output "airport_drupal_hosting_url" {
  description = "Firebase Hosting URL"
  value       = module.apps.airport_drupal_hosting_url
}

output "pxml_wif_provider" {
  description = "WIF_PROVIDER for pxml-website repo GitHub secrets"
  value       = module.apps.pxml_wif_provider
}

output "pxml_gcp_sa_email" {
  description = "GCP_SA_EMAIL for pxml-website repo GitHub secrets"
  value       = module.apps.pxml_gcp_sa_email
}

output "pxml_cloud_run_url" {
  description = "pxml playground Cloud Run service URL"
  value       = module.apps.pxml_cloud_run_url
}

output "pxml_hosting_url" {
  description = "pxml Firebase Hosting URL"
  value       = module.apps.pxml_hosting_url
}

output "personal_drive_wif_provider" {
  description = "WIF_PROVIDER for personal-drive repo GitHub secrets"
  value       = module.apps.personal_drive_wif_provider
}

output "personal_drive_gcp_sa_email" {
  description = "GCP_SA_EMAIL for personal-drive repo GitHub secrets"
  value       = module.apps.personal_drive_gcp_sa_email
}

output "visual_claude_wif_provider" {
  description = "WIF_PROVIDER for visual-claude repo GitHub secrets"
  value       = module.apps.visual_claude_wif_provider
}

output "visual_claude_gcp_sa_email" {
  description = "GCP_SA_EMAIL for visual-claude repo GitHub secrets"
  value       = module.apps.visual_claude_gcp_sa_email
}

output "visual_claude_cloud_run_url" {
  description = "Cloud Run URL for visual-claude"
  value       = module.apps.visual_claude_cloud_run_url
}

output "visual_claude_pictures_bucket" {
  description = "Bucket holding visual-claude pictures"
  value       = module.apps.visual_claude_pictures_bucket
}

output "visual_claude_web_app_id" {
  description = "Firebase web app id for visual-claude"
  value       = module.apps.visual_claude_web_app_id
}

output "visual_claude_web_config" {
  description = "Firebase web config for the visual-claude build"
  value       = module.apps.visual_claude_web_config
}

output "player_wif_provider" {
  description = "WIF_PROVIDER for the kids-player repo GitHub secrets"
  value       = module.apps.player_wif_provider
}

output "player_gcp_sa_email" {
  description = "GCP_SA_EMAIL for the kids-player repo GitHub secrets"
  value       = module.apps.player_gcp_sa_email
}

output "player_cloud_run_url" {
  description = "Cloud Run service URL for player"
  value       = module.apps.player_cloud_run_url
}

output "player_data_bucket" {
  description = "GCS bucket holding the player video library"
  value       = module.apps.player_data_bucket
}

output "player_hosting_url" {
  description = "Firebase Hosting URL for player"
  value       = module.apps.player_hosting_url
}

output "player_custom_domain" {
  description = "Custom domain for player"
  value       = module.apps.player_custom_domain
}

output "zig_directory_custom_domain" {
  description = "Custom domain for zig-directory"
  value       = module.apps.zig_directory_custom_domain
}

output "zig_directory_required_dns" {
  description = "DNS records required at the registrar to verify and serve the zig-directory custom domain"
  value       = module.apps.zig_directory_required_dns
}
