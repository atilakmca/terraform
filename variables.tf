variable "project_id" {
  description = "GCP Project ID"
  type        = string
}

variable "region" {
  description = "GCP Region for Workflow & Scheduler"
  type        = string
  default     = "us-central1"
}

variable "gcs_bucket_name" {
  description = "Existing GCS bucket name"
  type        = string
}

variable "gcs_source_prefix" {
  description = "Source folder prefix (with trailing slash)"
  type        = string
  default     = "incoming/"
}

variable "gcs_destination_prefix" {
  description = "Destination folder prefix (with trailing slash)"
  type        = string
  default     = "processed/"
}

variable "cron_schedule" {
  description = "Cron schedule for Cloud Scheduler"
  type        = string
  default     = "*/5 * * * *"  # every 5 minutes
}
 variable "scheduler_service_account" {
   description = "Service account email for Cloud Scheduler to invoke the workflow"
   type        = string
   default = "serviceAccount: gcs-bucket-copy-sa@glossy-receiver-468100-d6.iam.gserviceaccount.com"
 }