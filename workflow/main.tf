terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.39"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}

# Enable required APIs
resource "google_project_service" "workflows" {
  service = "workflows.googleapis.com"
}
resource "google_project_service" "scheduler" {
  service = "cloudscheduler.googleapis.com"
}
resource "google_project_service" "iam" {
  service = "iam.googleapis.com"
}

# Service account for Scheduler to trigger Workflow
resource "google_service_account" "scheduler_sa" {
  account_id   = "gcs-scheduler-sa"
  display_name = "Scheduler Service Account"
}

# Give Scheduler SA permission to run workflows
resource "google_project_iam_member" "workflow_invoker" {
  project = var.project_id
  role    = "roles/workflows.invoker"
  member  = "serviceAccount:${google_service_account.scheduler_sa.email}"
}

/*# Workflow definition
resource "google_workflows_workflow" "gcs_copy" {
  name        = "gcs-copy-scheduled"
  region      = var.region
  description = "Copy files weekly from source to target GCS bucket"
  source_contents = file("${path.module}/main.yml")
  labels = {
    bucket_name = var.bucket_name
  }

}*/

resource "google_workflows_workflow" "gcs_copy" {
  name        = "gcs-copy-workflow"
  region      = var.region
  description = "Copy all files from one folder to another"
  source_contents = file("${path.module}/main.yml")
}


/*# Scheduler Job (every Monday 2AM UTC)
resource "google_cloud_scheduler_job" "weekly_copy" {
  name        = "weekly-gcs-copy"
  description = "Run workflow weekly"
  schedule    = "0 2 * * 1"
  time_zone   = "UTC"

  http_target {
    http_method = "POST"
    uri         = "https://workflowexecutions.googleapis.com/v1/projects/${var.project_id}/locations/${var.region}/workflows/${google_workflows_workflow.gcs_copy.name}/executions"
    oauth_token {
      service_account_email = google_service_account.scheduler_sa.email
    }
  }
}*/

resource "google_cloud_scheduler_job" "weekly_copy" {
  name        = "weekly-gcs-copy"
  description = "Run workflow weekly"
  schedule    = "0/2 * * * *"   # every 2 minutes for testing, change to "0 2 * * 1" for weekly
  time_zone   = "UTC"

  http_target {
    http_method = "POST"
    uri         = "https://workflowexecutions.googleapis.com/v1/projects/${var.project_id}/locations/${var.region}/workflows/${google_workflows_workflow.gcs_copy.name}/executions"
    body = base64encode(jsonencode({
      argument = jsonencode({
        bucket        = var.bucket_name
        source_prefix = var.source_prefix
        dest_prefix   = var.dest_prefix
      })
    }))


    oauth_token {
      service_account_email = google_service_account.scheduler_sa.email
    }
  }

  depends_on = [
    google_workflows_workflow.gcs_copy,
    google_project_iam_member.workflow_invoker
  ]
}

