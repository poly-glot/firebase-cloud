locals {
  deployable_services = {
    academy            = ["academy"]
    airport-drupal     = ["airport-drupal", "airport-web"]
    amazing-landing    = ["amazing-landing-api"]
    azadi              = ["azadi-api"]
    azadi-go           = ["azadi-go-api"]
    azadi-helidon      = ["azadi-helidon-api"]
    boxes              = ["boxes"]
    c2pa-demo          = ["c2pa-demo"]
    careerpost         = ["careerpost"]
    cdc-directory      = ["cdc-directory"]
    cms                = ["cms"]
    flyvipcms          = ["flyvipcms"]
    flyvipcms-net      = ["flyvipcms-net"]
    halveron           = ["halveron"]
    hooklab            = ["hooklab-api"]
    legal              = ["legal"]
    mocktail           = ["mocktail", "mocktail-email-auth"]
    parley             = ["parley"]
    personal-drive     = ["personal-drive"]
    personal-site-2026 = ["personal-site-2026"]
    photobank          = ["photobank"]
    pxml               = ["pxml-playground"]
    shehryar           = ["shehryar-api"]
    ticketlist         = ["ticketlist-edge"]
    visual-claude      = ["visual-claude"]
    wealth             = ["wealth"]
    wordpress-sample   = ["wordpress-sample"]

    agile-poker = [
      "agile-claimadmintoken",
      "agile-cleanup",
      "agile-createroom",
      "agile-login",
      "agile-requestadminpromotion",
      "agile-resolvepromotion",
      "agile-voteonpromotion",
    ]

    openguessr = [
      "cleanup",
      "creategame",
      "generatelocationpool",
      "joingame",
      "login",
      "nextround",
      "requesthostpromotion",
      "resolvehostpromotion",
      "revealround",
      "seedlocationpool",
      "startgame",
      "submitguess",
      "submitmiss",
      "transferhost",
      "voteonhostpromotion",
    ]

    zig-directory = [
      "zig-directory-facts",
      "zig-directory-reader",
      "zig-directory-search",
      "zig-directory-web",
      "zig-directory-writer",
    ]
  }

  deployable_jobs = {
    academy        = ["academy-bootstrap"]
    airport-drupal = ["airport-drupal-bootstrap", "airport-drupal-cron"]
    azadi-helidon  = ["azadi-helidon-api-migrate"]
    boxes          = ["boxes-bootstrap"]
    flyvipcms-net  = ["flyvipcms-net-migrate"]
    halveron       = ["halveron-bootstrap"]
    legal          = ["legal-bootstrap"]
    parley         = ["parley-bootstrap"]
    ticketlist     = ["nightly-stress"]
    wealth         = ["wealth-bootstrap"]
    zig-directory  = ["zig-directory-merge"]
  }

  firebase_deploy_roles = {
    agile-poker   = ["roles/cloudfunctions.developer", "roles/firebasedatabase.admin"]
    azadi-helidon = ["roles/datastore.indexAdmin"]
    hooklab       = ["roles/datastore.indexAdmin", "roles/firebaserules.admin"]
    mocktail      = ["roles/datastore.indexAdmin", "roles/firebaserules.admin"]
    openguessr    = ["roles/cloudfunctions.developer", "roles/firebasedatabase.admin"]
    visual-claude = ["roles/datastore.indexAdmin", "roles/firebaserules.admin", "roles/firebasestorage.viewer"]
  }

  service_regions = merge(
    { for name in local.deployable_services["agile-poker"] : name => "europe-west1" },
    { visual-claude = "europe-west1" },
  )

  service_deployers = merge([for app, names in local.deployable_services : { for name in names : name => app }]...)
  job_deployers     = merge([for app, names in local.deployable_jobs : { for name in names : name => app }]...)

  firebase_deployers = merge([
    for app, roles in local.firebase_deploy_roles : { for role in roles : "${app} ${role}" => { app = app, role = role } }
  ]...)
}

resource "google_cloud_run_v2_service_iam_member" "deployer" {
  for_each = local.service_deployers

  location = lookup(local.service_regions, each.key, var.region)
  member   = "serviceAccount:${each.value}-ci-cd@${var.project_id}.iam.gserviceaccount.com"
  name     = each.key
  project  = var.project_id
  role     = "roles/run.admin"

  depends_on = [module.cdc_directory_cloud_run]
}

resource "google_cloud_run_v2_job_iam_member" "deployer" {
  for_each = local.job_deployers

  location = var.region
  member   = "serviceAccount:${each.value}-ci-cd@${var.project_id}.iam.gserviceaccount.com"
  name     = each.key
  project  = var.project_id
  role     = "roles/run.admin"
}

resource "google_project_iam_member" "firebase_deployer" {
  for_each = local.firebase_deployers

  member  = "serviceAccount:${each.value.app}-ci-cd@${var.project_id}.iam.gserviceaccount.com"
  project = var.project_id
  role    = each.value.role
}
