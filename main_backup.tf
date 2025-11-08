/*terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 4.49.0"
    }
  }
}


provider "google" {
  project = var.project_id
  region  = var.region
  credentials = "gcs-bucket-copy.json"
}

/* resource "google_service_account" "workflow_sa" {
  account_id   = "workflow-gcs-sa"
  display_name = "Workflow GCS Service Account"
  //email        =  "gcs-bucket-copy-sa@glossy-receiver-468100-d6.iam.gserviceaccount.com"
} */

/* resource "google_project_iam_member" "workflow_sa_storage_admin" {
  project = var.project_id
  role    = "roles/storage.objectAdmin"
  member  = "serviceAccount:${google_service_account.workflow_sa.email}"
}

resource "google_workflows_workflow" "gcs_copy_workflow" {
  name            = "gcs-folder-copy-workflow"
  region          = var.region
  description     = "Copy files from one folder to another inside same GCS bucket"
  service_account = google_service_account.workflow_sa.email

  source_contents = templatefile("${path.module}/workflow.tpl", {
    TF_BUCKET = var.gcs_bucket_name,
    TF_SRC    = var.gcs_source_prefix,
    TF_DST    = var.gcs_destination_prefix,
  })
}

resource "google_service_account" "scheduler_sa" {
  account_id   = "scheduler-invoke-sa"
  display_name = "Cloud Scheduler Service Account"
}

/* resource "google_workflows_workflow_iam_member" "allow_scheduler" {
  region   = google_workflows_workflow.gcs_copy_workflow.region
  workflow = google_workflows_workflow.gcs_copy_workflow.name
  role     = "roles/workflows.invoker"
  member   = "serviceAccount:${google_service_account.scheduler_sa.email}"
}

resource "google_cloud_scheduler_job" "gcs_copy_job" {
  name        = "gcs-copy-job"
  description = "Triggers the GCS copy workflow"
  schedule    = "* * * * *" #   Every minute

  time_zone   = "America/New_York"

  http_target {
    http_method = "POST"
      uri = "https://workflowexecutions.googleapis.com/v1/projects/glossy-receiver-468100-d6/locations/us-central1/workflows/gcs_copy_workflow/executions"
    oauth_token {
      service_account_email = google_service_account.scheduler_sa.email
    }
  }
}



/* resource "google_workflows_workflow_iam_member" "allow_scheduler" {
  project = var.project_id
  region  = var.region
  workflow = google_workflows_workflow.gcs_copy_workflow.name
  role     = "roles/workflows.invoker"
  member   = "serviceAccount:${google_service_account.scheduler_sa.email}"
} */

