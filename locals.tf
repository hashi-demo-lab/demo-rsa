locals {
  name_prefix = "${var.project_name}-${var.environment}"

  assets_bucket_prefix         = lower(replace(local.name_prefix, "_", "-"))
  default_subnet_ids           = tolist(data.aws_subnets.default.ids)
  dynamodb_table_name          = "${local.name_prefix}-data"
  dynamodb_throttle_alarm_name = "${local.name_prefix}-dynamodb-throttles"
  lambda_environment_variables = {
    ASSETS_BUCKET_NAME = module.assets_bucket.s3_bucket_name
    TABLE_NAME         = module.data_table.dynamodb_table_id
  }
  lambda_error_alarm_name = "${local.name_prefix}-lambda-errors"
  lambda_function_name    = "${local.name_prefix}-app"
  lambda_log_group_arn    = "arn:${data.aws_partition.current.partition}:logs:${var.aws_region}:${data.aws_caller_identity.current.account_id}:log-group:/aws/lambda/${local.lambda_function_name}"
  lambda_log_group_arns = [
    local.lambda_log_group_arn,
    "${local.lambda_log_group_arn}:*",
  ]
  lambda_role_name = "${local.name_prefix}-lambda-role"
  lambda_s3_access_resource_arns = [
    module.assets_bucket.s3_bucket_arn,
    "${module.assets_bucket.s3_bucket_arn}/*",
  ]
  lambda_security_group_name = "${local.name_prefix}-lambda"
  lambda_security_group_ids  = [module.lambda_security_group.security_group_id]
  lambda_throttle_alarm_name = "${local.name_prefix}-lambda-throttles"
  lambda_dynamodb_access_resource_arns = [
    module.data_table.dynamodb_table_arn,
  ]
}
