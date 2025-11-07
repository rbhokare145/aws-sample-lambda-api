# AWS Lambda API Gateway Terraform Module

## Architecture Diagram

```
Vendor System
   |
   |---> GET /sysdata (API Gateway)
   |
Lambda Function
   |
   |---> DynamoDB (Read Data)
   |
Batch (Load Data)
   |
Internal System
```

## Justification for AWS Services getting used

- **AWS Lambda**: Serverless compute for scalable, cost-effective, and managed execution of code. No need to manage servers, scales automatically, and only incurs cost when invoked.
- **DynamoDB**: Fully managed NoSQL database, ideal for fast, scalable, and reliable data storage and retrieval. Pay-per-request model optimizes cost for unpredictable workloads.
- **API Gateway**: Securely exposes Lambda as a RESTful API endpoint. Handles authentication, throttling, and monitoring. Enables public access to the GET /sysdata endpoint.

## Operational Requirements & Solution

- **Monitoring & Alerting**: CloudWatch logs and metric alarms for Lambda errors and performance. API Gateway metrics for request/response monitoring.
- **Security**: IAM roles restrict Lambda permissions. Security groups control network access. Secrets Manager stores sensitive data. API Gateway exposes only GET /sysdata publicly.
- **Cost Awareness**: Serverless and pay-per-request models for Lambda and DynamoDB minimize costs. No idle resource charges.
- **Scalability**: Lambda and DynamoDB scale automatically with demand. API Gateway supports high concurrency.
- **Performance**: Lambda and DynamoDB are designed for sub-second response times. API Gateway provides low-latency routing.
- **Observability**: CloudWatch logs, metrics, and alarms provide full visibility into API, Lambda, and DynamoDB operations.

## Usage

1. Configure variables in `terraform.tfvars`.
2. Run `terraform init`, `terraform plan`, and `terraform apply`.
3. The public API endpoint will be output as `api_gateway_url`.

## Notes
- VPC and subnets must already exist and be provided as input variables.
- Replace the Lambda code (`lambda.zip`) with your implementation for reading from DynamoDB.
