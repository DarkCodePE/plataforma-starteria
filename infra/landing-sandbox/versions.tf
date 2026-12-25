terraform {
  required_version = ">= 1.17.3, < 2.0.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.64.0"
    }
  }

  backend "s3" {
    bucket              = "starteria-landing-tfstate-634845602060"
    key                 = "landing-sandbox/terraform.tfstate"
    region              = "us-east-2"
    encrypt             = true
    use_lockfile        = true
    allowed_account_ids = ["634845602060"]
  }
}

provider "aws" {
  region              = "us-east-2"
  allowed_account_ids = ["634845602060"]
}
