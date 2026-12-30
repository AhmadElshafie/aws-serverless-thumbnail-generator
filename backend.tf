terraform {
  backend "s3" {
    bucket = "elshafie-amz-bucket"
    key    = "thumbnail-app/dev/terraform.tfstate"
    region = "eu-north-1"
    use_lockfile = true
  }
}
