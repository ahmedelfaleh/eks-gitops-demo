terraform {
  required_version = ">= 1.6"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
    helm = {
      source  = "hashicorp/helm"
      version = "~> 3.0"
    }
  }

  # Demo uses local state. For real projects, use an S3 backend with locking:
  # backend "s3" {
  #   bucket       = "my-tf-state-bucket"
  #   key          = "eks-gitops-demo/terraform.tfstate"
  #   region       = "eu-west-1"
  #   use_lockfile = true
  # }
}
