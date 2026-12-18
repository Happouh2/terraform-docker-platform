# Keep the state file in the state store (an S3-style bucket) instead of on
# this disk, with a lock file so two people can't change it at the same time.
# Same settings as AWS S3, plus the lines that point it at RustFS on dockerlab.
# The key and password come from ~/.tf-state-store.env, never from this file.
terraform {
  backend "s3" {
    bucket       = "tfstate"
    key          = "docker-platform/terraform.tfstate"
    region       = "us-east-1"
    use_lockfile = true

    # Only because this is RustFS on dockerlab, not real AWS:
    endpoints                   = { s3 = "http://localhost:9000" }
    use_path_style              = true
    skip_credentials_validation = true
    skip_requesting_account_id  = true
    skip_metadata_api_check     = true
    skip_region_validation      = true
  }
}
