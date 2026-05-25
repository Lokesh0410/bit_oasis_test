terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}


terraform {
  backend "s3" {
    bucket = "amzn-bitoasis-candidate-bucket"
    key    = "assessment.tfstate"
    region = "us-east-2"
  }
}