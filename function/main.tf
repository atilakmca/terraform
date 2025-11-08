terraform {
  required_version = ">= 1.3.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 6.0"
    }
  }
}


provider "google" {
  project     = var.project_id
  region      = var.region
}

# Enable required APIs
resource "google_project_service" "cloudfunctions" {
  project = var.project_id
  service = "cloudfunctions.googleapis.com"
}

resource "google_project_service" "cloudbuild" {
  project = var.project_id
  service = "cloudbuild.googleapis.com"
}

resource "google_project_service" "cloudscheduler" {
  project = var.project_id
  service = "cloudscheduler.googleapis.com"
}

resource "google_project_service" "iam" {
  project = var.project_id
  service = "iam.googleapis.com"
}

resource "google_project_service" "storage" {
  project = var.project_id
  service = "storage.googleapis.com"
}





# --------------------
# Bucket to store function code
# --------------------j
resource "google_storage_bucket" "function_bucket" {
  name          = "${var.project_id}-function-code1"
  location      = var.region
  force_destroy = true
}
resource "google_storage_bucket" "destination_bucket" {
  name          = "destination-bucket-0501"
  location      = var.region
  force_destroy = true
}
# Archive function code
data "archive_file" "function_zip" {
  type        = "zip"
  source_dir  = "${path.module}/function"
  output_path = "${path.module}/function.zip"
}

resource "google_storage_bucket_object" "function_archive" {
  name   = "function.zip"
  bucket = google_storage_bucket.function_bucket.name
  source = data.archive_file.function_zip.output_path
}

# --------------------
# Cloud Function (HTTP Trigger)
# --------------------
resource "google_cloudfunctions_function" "gcs_copy" {
  name        = "copy-gcs-files"
  runtime     = "python310"
  region      = var.region
  entry_point = "copy_all_files"

  available_memory_mb   = 256
  source_archive_bucket = google_storage_bucket.function_bucket.name
  source_archive_object = google_storage_bucket_object.function_archive.name
  trigger_http          = true

  environment_variables = {
    GCS_BUCKET_NAME        = var.gcs_bucket_name
    GCS_SOURCE_PREFIX      = var.gcs_source_prefix
    GCS_DESTINATION_PREFIX = var.gcs_destination_prefix
  }


}



# --------------------
# IAM Binding (make function invokable by Scheduler service account)
# --------------------
resource "google_cloudfunctions_function_iam_member" "invoker" {
  project        = var.project_id
  region         = var.region
  cloud_function = google_cloudfunctions_function.gcs_copy.name
  role           = "roles/cloudfunctions.invoker"
  member         = "serviceAccount:${var.scheduler_service_account}"
}

# --------------------
# Cloud Scheduler Job
# --------------------
resource "google_cloud_scheduler_job" "weekly_trigger" {
  name        = "weekly-gcs-copy"
  description = "Runs GCS copy function weekly"
  schedule    = "*/2 * * * *" # every 2 mins
  time_zone   = "UTC"

  http_target {
    uri         = google_cloudfunctions_function.gcs_copy.https_trigger_url
    http_method = "GET"

    oidc_token {
      service_account_email = var.scheduler_service_account
      audience              = google_cloudfunctions_function.gcs_copy.https_trigger_url
    }
  }
}
