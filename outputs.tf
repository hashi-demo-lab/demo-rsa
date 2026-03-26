output "assets_bucket_arn" {
  description = "S3 bucket ARN."
  value       = module.assets_bucket.s3_bucket_arn
}

output "assets_bucket_name" {
  description = "S3 bucket name."
  value       = module.assets_bucket.s3_bucket_name
}

output "dynamodb_table_arn" {
  description = "DynamoDB table ARN."
  value       = module.data_table.dynamodb_table_arn
}

output "dynamodb_table_id" {
  description = "DynamoDB table name or identifier."
  value       = module.data_table.dynamodb_table_id
}

output "dynamodb_throttle_alarm_id" {
  description = "DynamoDB throttled requests alarm identifier."
  value       = module.dynamodb_throttle_alarm.cloudwatch_metric_alarm_id
}

output "lambda_error_alarm_id" {
  description = "Lambda error alarm identifier."
  value       = module.lambda_error_alarm.cloudwatch_metric_alarm_id
}

output "lambda_function_name" {
  description = "Lambda function name."
  value       = module.application_lambda.lambda_function_name
}

output "lambda_function_url" {
  description = "HTTPS Lambda Function URL endpoint."
  value       = module.application_lambda.lambda_function_url
}

output "lambda_log_group_name" {
  description = "Lambda CloudWatch log group name."
  value       = module.application_lambda.lambda_cloudwatch_log_group_name
}

output "lambda_throttle_alarm_id" {
  description = "Lambda throttle alarm identifier."
  value       = module.lambda_throttle_alarm.cloudwatch_metric_alarm_id
}
