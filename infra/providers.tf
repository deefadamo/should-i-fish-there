locals {
  default_tags = {
    Project   = var.project
    Env       = var.env
    Owner     = var.owner
    ManagedBy = "terraform"
  }
}

provider "aws" {
  region = var.region

  default_tags {
    tags = local.default_tags
  }
}

# Only for the CloudFront web ACL and certificate, which must be in us-east-1.
provider "aws" {
  alias  = "us_east_1"
  region = "us-east-1"

  default_tags {
    tags = local.default_tags
  }
}
