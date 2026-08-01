terraform {
  required_version = ">= 1.6.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.40"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }

  # backend "s3" {
  #   bucket         = "YOUR-TFSTATE-BUCKET"
  #   key            = "aws-ha-3tier-platform/terraform.tfstate"
  #   region         = "ap-south-1"
  #   dynamodb_table = "alz-tfstate-lock"
  #   encrypt        = true
  # }
}
