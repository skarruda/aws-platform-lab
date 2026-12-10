provider "aws" {
  region = var.region

  default_tags {
    tags = {
      project     = var.project
      environment = var.environment
      managed_by  = "terraform"
    }
  }
}

module "site" {
  source = "../../modules/static-site"

  name_prefix = "${var.project}-${var.environment}"
  source_dir  = "${path.root}/../../app"
}
