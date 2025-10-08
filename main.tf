terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 4.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

module "lambda_api" {
  source = "./modules/lambda_api"
  lambda_function_name = var.lambda_function_name
  dynamodb_table_name  = var.dynamodb_table_name
  api_gateway_name     = var.api_gateway_name
  vpc_id               = var.vpc_id
  subnet_ids           = var.subnet_ids
}
