resource "aws_dynamodb_table" "sysdata" {
  name         = var.dynamodb_table_name
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "id"

  attribute {
    name = "id"
    type = "S"
  }

  tags = {
    Name = var.dynamodb_table_name
  }
}

resource "aws_iam_role" "lambda_exec" {
  name = "lambda_exec_role"
  assume_role_policy = data.aws_iam_policy_document.lambda_assume_role.json
}

data "aws_iam_policy_document" "lambda_assume_role" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }
  }
}

resource "aws_iam_role_policy_attachment" "lambda_policy" {
  role       = aws_iam_role.lambda_exec.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_lambda_function" "sysdata" {
  function_name = var.lambda_function_name
  role          = aws_iam_role.lambda_exec.arn
  handler       = "index.handler"
  runtime       = "python3.9"
  filename      = "${path.module}/lambda.zip"
  source_code_hash = filebase64sha256("${path.module}/lambda.zip")
  environment {
    variables = {
      DYNAMODB_TABLE = aws_dynamodb_table.sysdata.name
    }
  }
  vpc_config {
    subnet_ids         = var.subnet_ids
    security_group_ids = [aws_security_group.lambda_sg.id]
  }
}

resource "aws_security_group" "lambda_sg" {
  name        = "lambda_sg"
  description = "Security group for Lambda"
  vpc_id      = var.vpc_id
  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_api_gateway_rest_api" "sysdata_api" {
  name        = var.api_gateway_name
  description = "API Gateway for Lambda sysdata"
}

resource "aws_api_gateway_resource" "sysdata" {
  rest_api_id = aws_api_gateway_rest_api.sysdata_api.id
  parent_id   = aws_api_gateway_rest_api.sysdata_api.root_resource_id
  path_part   = "sysdata"
}

resource "aws_api_gateway_method" "get_sysdata" {
  rest_api_id   = aws_api_gateway_rest_api.sysdata_api.id
  resource_id   = aws_api_gateway_resource.sysdata.id
  http_method   = "GET"
  authorization = "NONE"
}

resource "aws_api_gateway_integration" "lambda_integration" {
  rest_api_id             = aws_api_gateway_rest_api.sysdata_api.id
  resource_id             = aws_api_gateway_resource.sysdata.id
  http_method             = aws_api_gateway_method.get_sysdata.http_method
  integration_http_method = "POST"
  type                    = "AWS_PROXY"
  uri                     = aws_lambda_function.sysdata.invoke_arn
}

resource "aws_api_gateway_deployment" "sysdata_deploy" {
  depends_on = [aws_api_gateway_integration.lambda_integration]
  rest_api_id = aws_api_gateway_rest_api.sysdata_api.id
  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_cloudwatch_log_group" "lambda_log" {
  name              = "/aws/lambda/${aws_lambda_function.sysdata.function_name}"
  retention_in_days = 14
}

resource "aws_cloudwatch_metric_alarm" "lambda_error_alarm" {
  alarm_name          = "LambdaErrorAlarm"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "1"
  metric_name         = "Errors"
  namespace           = "AWS/Lambda"
  period              = "60"
  statistic           = "Sum"
  threshold           = "1"
  alarm_description   = "Alarm for Lambda errors"
  dimensions = {
    FunctionName = aws_lambda_function.sysdata.function_name
  }
}

resource "aws_secretsmanager_secret" "lambda_secret" {
  name = "lambda_api_secret"
}

output "lambda_function_arn" {
  value = aws_lambda_function.sysdata.arn
}

output "api_gateway_url" {
  value = "https://${aws_api_gateway_rest_api.sysdata_api.id}.execute-api.${var.aws_region}.amazonaws.com/prod/sysdata"
}

output "dynamodb_table_arn" {
  value = aws_dynamodb_table.sysdata.arn
}
