provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project   = "fuckad"
      ManagedBy = "terraform"
      Issue     = "9"
    }
  }
}

# CloudFront, ACM (custom domain), and vended-log delivery APIs are us-east-1.
provider "aws" {
  alias  = "us_east_1"
  region = "us-east-1"

  default_tags {
    tags = {
      Project   = "fuckad"
      ManagedBy = "terraform"
      Issue     = "9"
    }
  }
}
