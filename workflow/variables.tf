variable "project_id" {
  type = string
  description = "GCP Project ID"
  default = "glossy-receiver-468100-d6"
}
variable "region"     {
  type = string
  default = "us-central1"
}
variable "bucket_name" {
  type = string
  default = "ganga0501-test-bucket"
}
variable "source_prefix" {
  type = string
  default = "ganga0501-test-bucket/target-folder/"
}
variable "dest_prefix"   {
  type = string
  default = "ganga0501-test-bucket/source-folder/"
}
