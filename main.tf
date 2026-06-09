terraform {
  required_version = ">= 1.5"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # Store state in your S3 bucket
  backend "s3" {
    bucket  = "kinetix-engine-outputs-victor"
    key     = "terraform/state.tfstate"
    region  =  "us-east-1"
    encrypt = true
  }
}

provider "aws" {
  region = var.aws_region
}
