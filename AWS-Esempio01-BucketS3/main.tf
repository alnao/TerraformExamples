terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.region
}

locals {
  common_tags = var.tags
}

resource "aws_s3_bucket" "example" {
  bucket        = var.bucket_name
  force_destroy = var.force_destroy
  tags          = merge(local.common_tags, { Name = "aws-esempio01.bucket" })
}

resource "aws_s3_bucket_versioning" "this" {
  bucket = aws_s3_bucket.example.id
  versioning_configuration {
    status = var.versioning_enabled ? "Enabled" : "Suspended"
  }
}