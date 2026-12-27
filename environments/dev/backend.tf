terraform {
  backend "s3" {
    bucket       = "kunal-1-tf-state" # Must be globally unique
    key          = "dev/terraform.tfstate"           # Change to prod/ for production
    region       = "ap-southeast-2"
    encrypt      = true
    use_lockfile = true # Native S3 state locking (no separate DynamoDB table needed)
  }
}