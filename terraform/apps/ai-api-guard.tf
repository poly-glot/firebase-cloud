resource "google_monitoring_notification_channel" "ai_api_guard_email" {
  project      = var.project_id
  display_name = "AI API guard alerts"
  type         = "email"

  labels = {
    email_address = var.devbox_alert_email
  }
}

resource "google_monitoring_alert_policy" "ai_api_enabled" {
  project      = var.project_id
  display_name = "Gemini or Vertex AI API was enabled"
  combiner     = "OR"

  conditions {
    display_name = "AI API enabled"

    condition_matched_log {
      filter = "logName=\"projects/${var.project_id}/logs/cloudaudit.googleapis.com%2Factivity\" AND protoPayload.serviceName=\"serviceusage.googleapis.com\" AND protoPayload.methodName=~\"EnableServices?$\" AND (\"aiplatform.googleapis.com\" OR \"firebasevertexai.googleapis.com\" OR \"generativelanguage.googleapis.com\")"
    }
  }

  alert_strategy {
    notification_rate_limit {
      period = "300s"
    }
  }

  documentation {
    content   = "Someone enabled a Gemini or Vertex AI API. These stay off after an API key was stolen on 2026-12-21. If this was not you, disable it with: gcloud services disable aiplatform.googleapis.com generativelanguage.googleapis.com firebasevertexai.googleapis.com --project ${var.project_id}, then check who enabled it in the audit log and delete any API key you do not recognise."
    mime_type = "text/markdown"
  }

  notification_channels = [google_monitoring_notification_channel.ai_api_guard_email.id]
}
