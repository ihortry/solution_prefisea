# The plugin that lets Terraform talk to AWS
terraform {
  required_providers {
    aws = {
      # Where Terraform downloads it from
      source = "hashicorp/aws"
      # Version 6.75 or newer, but not 7
      version = "~> 6.75"
    }
  }
}

# Build everything in Frankfurt
provider "aws" {
  region = "eu-central-1"
}

# Find the network that every AWS account already has
data "aws_vpc" "default" {
  default = true
}

# Find the parts (subnets) of that network
data "aws_subnets" "default" {
  # Only the subnets that belong to the network above
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
  # Only the ones AWS made for us
  filter {
    name   = "default-for-az"
    values = ["true"]
  }
}
