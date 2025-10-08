variable "lambda_function_name" {
  type = string
}

variable "dynamodb_table_name" {
  type = string
}

variable "api_gateway_name" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "subnet_ids" {
  type = list(string)
}

variable "aws_region" {
  type = string
}
