# The bucket name cannot be a variable here. It is passed at init time:
#   terraform init -backend-config=backend.hcl
# (see backend.hcl.example; CI passes -backend-config="bucket=...").
terraform {
  backend "s3" {
    key          = "envs/dev/terraform.tfstate"
    region       = "ca-central-1"
    encrypt      = true
    use_lockfile = true # native S3 locking, no DynamoDB table needed
  }
}
