# terraform
terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
    http = {
      source  = "hashicorp/http"
      version = "~> 3.4"
    }
  }
}

# aws
provider "aws" {
  region = var.regiao

  default_tags {
    tags = {
      Projeto    = "XPTO"
      Disciplina = "Redes de Computadores"
      CriadoPor  = "Terraform"
    }
  }
}
