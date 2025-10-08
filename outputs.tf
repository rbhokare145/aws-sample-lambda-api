output "lambda_function_arn" {
  value = module.lambda_api.lambda_function_arn
}

output "api_gateway_url" {
  value = module.lambda_api.api_gateway_url
}

output "dynamodb_table_arn" {
  value = module.lambda_api.dynamodb_table_arn
}
