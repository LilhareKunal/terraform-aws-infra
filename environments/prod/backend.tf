terraform {
  backend "s3" {
    bucket       = "kunal-1-tf-state"       # Same bucket as dev
    key          = "prod/terraform.tfstate" # Separate state file for prod
    region       = "ap-southeast-2"
    encrypt      = true
    use_lockfile = true
  }
}