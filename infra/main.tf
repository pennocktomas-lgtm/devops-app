terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.75.0"
    }
  }

  backend "s3" {
    bucket       = "bpp-devops-s3-tf-bucket"
    key          = "devops-tf.tfstate"
    region       = "us-east-1"
    use_lockfile = true
  }
}

provider "aws" {
  region = "us-east-1"
}

resource "aws_ecr_repository" "aws-devops-tf" {
  name                 = "devops-app"
  image_tag_mutability = "IMMUTABLE"
  force_delete         = true
}