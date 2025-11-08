from google.cloud import storage

def copy_all_files(request=None):
    """
    Copies all files from source folder to destination folder within the same GCS bucket.
    Uses environment variables set via Terraform.
    """
    # Get values from environment variables (set via Terraform)
    # bucket_name = os.environ.get("BUCKET_NAME")
    #source_prefix = os.environ.get("SOURCE_PREFIX")
    #dest_prefix = os.environ.get("DEST_PREFIX")


    bucket_name   = "ganga0501-test-bucket"
    source_prefix =  "target-folder/"
    dest_prefix   =  "source-folder/"

    #print values for these bucket_name, source_prefix, dest_prefix
    print(f"Bucket Name2: {bucket_name}")
    print(f"Source Prefix2: {source_prefix}")
    print(f"Destination Prefix2: {dest_prefix}")


    if not bucket_name or not source_prefix or not dest_prefix:
        return "Environment variables BUCKET_NAME, SOURCE_PREFIX, DEST_PREFIX must be set", 500

    client = storage.Client()
    bucket = client.bucket(bucket_name)

    blobs = client.list_blobs(bucket_name, prefix=source_prefix)

    for blob in blobs:
        if blob.name.endswith("/"):
            continue  # skip folder placeholders
        dest_blob_name = dest_prefix + blob.name[len(source_prefix):]
        bucket.copy_blob(blob, bucket, dest_blob_name)
        print(f"Copied {blob.name} to {dest_blob_name}")

    return f"All files copied from {source_prefix} to {dest_prefix} in bucket {bucket_name}", 200
