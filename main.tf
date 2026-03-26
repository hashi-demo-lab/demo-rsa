data "aws_caller_identity" "current" {}

data "aws_partition" "current" {}

resource "random_id" "bucket_suffix" {
  byte_length = 4
}

module "assets_bucket" {
  source  = "app.terraform.io/hashi-demos-apj/s3-bucket/aws"
  version = "~> 6.0"

  bucket      = "${local.assets_bucket_prefix}-${random_id.bucket_suffix.hex}"
  environment = contains(["development", "sandbox"], var.environment) ? "dev" : var.environment

  versioning = {
    mfa_delete = false
    status     = true
  }

  server_side_encryption_configuration = {
    rule = {
      apply_server_side_encryption_by_default = {
        sse_algorithm = "AES256"
      }
    }
  }

  attach_deny_insecure_transport_policy = true
  attach_require_latest_tls_policy      = true
  block_public_acls                     = true
  block_public_policy                   = true
  force_destroy                         = var.bucket_force_destroy
  ignore_public_acls                    = true
  restrict_public_buckets               = true
}

module "data_table" {
  source  = "app.terraform.io/hashi-demos-apj/dynamodb-table/aws"
  version = "~> 5.2"

  attributes = [
    {
      name = "id"
      type = "S"
    },
  ]
  billing_mode                   = "PAY_PER_REQUEST"
  deletion_protection_enabled    = false
  hash_key                       = "id"
  name                           = local.dynamodb_table_name
  point_in_time_recovery_enabled = var.dynamodb_point_in_time_recovery_enabled
  server_side_encryption_enabled = true
}

module "lambda_security_group" {
  source  = "app.terraform.io/hashi-demos-apj/security-group/aws"
  version = "~> 5.3"

  egress_with_cidr_blocks = [
    {
      cidr_blocks = "0.0.0.0/0"
      description = "Allow HTTPS egress from the Lambda function."
      from_port   = 443
      protocol    = "tcp"
      to_port     = 443
    },
  ]
  ingress_with_cidr_blocks = []
  name                     = local.lambda_security_group_name
  vpc_id                   = data.aws_vpc.default.id
}

module "lambda_role" {
  source  = "app.terraform.io/hashi-demos-apj/iam/aws//modules/iam-role"
  version = "~> 6.2"

  create_inline_policy = true

  inline_policy_permissions = {
    dynamodb_access = {
      sid = "DynamoDBAccess"

      actions = [
        "dynamodb:BatchGetItem",
        "dynamodb:BatchWriteItem",
        "dynamodb:ConditionCheckItem",
        "dynamodb:DeleteItem",
        "dynamodb:GetItem",
        "dynamodb:PutItem",
        "dynamodb:Query",
        "dynamodb:Scan",
        "dynamodb:UpdateItem",
      ]
      resources = local.lambda_dynamodb_access_resource_arns
    }
    lambda_vpc_networking = {
      sid = "LambdaVpcNetworking"

      actions = [
        "ec2:AssignPrivateIpAddresses",
        "ec2:CreateNetworkInterface",
        "ec2:DeleteNetworkInterface",
        "ec2:DescribeNetworkInterfaces",
        "ec2:DescribeSubnets",
        "ec2:UnassignPrivateIpAddresses",
      ]
      resources = ["*"]
    }
    logs = {
      sid = "CloudWatchLogs"

      actions = [
        "logs:CreateLogGroup",
        "logs:CreateLogStream",
        "logs:PutLogEvents",
      ]
      resources = local.lambda_log_group_arns
    }
    s3_access = {
      sid = "S3Access"

      actions = [
        "s3:DeleteObject",
        "s3:GetObject",
        "s3:ListBucket",
        "s3:PutObject",
      ]
      resources = local.lambda_s3_access_resource_arns
    }
  }

  name            = local.lambda_role_name
  use_name_prefix = false

  trust_policy_permissions = {
    lambda = {
      actions = ["sts:AssumeRole"]
      principals = [
        {
          identifiers = ["lambda.amazonaws.com"]
          type        = "Service"
        },
      ]
    }
  }
}

module "application_lambda" {
  source  = "app.terraform.io/hashi-demos-apj/lambda/aws"
  version = "~> 8.1"

  authorization_type                = var.lambda_url_authorization_type
  cloudwatch_logs_retention_in_days = var.lambda_log_retention_days
  create_role                       = false
  create_lambda_function_url        = true
  environment_variables             = local.lambda_environment_variables
  function_name                     = local.lambda_function_name
  handler                           = var.lambda_handler
  lambda_role                       = module.lambda_role.arn
  memory_size                       = var.lambda_memory_size
  runtime                           = var.lambda_runtime
  source_path                       = var.lambda_source_path
  timeout                           = var.lambda_timeout
  use_existing_cloudwatch_log_group = true
  vpc_security_group_ids            = local.lambda_security_group_ids
  vpc_subnet_ids                    = local.default_subnet_ids
}

module "lambda_error_alarm" {
  source  = "app.terraform.io/hashi-demos-apj/cloudwatch/aws//modules/metric-alarm"
  version = "~> 5.7"

  alarm_actions       = []
  alarm_name          = local.lambda_error_alarm_name
  comparison_operator = "GreaterThanOrEqualToThreshold"
  dimensions = {
    FunctionName = module.application_lambda.lambda_function_name
  }
  evaluation_periods = 1
  metric_name        = "Errors"
  namespace          = "AWS/Lambda"
  period             = 60
  statistic          = "Sum"
  threshold          = 1
}

module "lambda_throttle_alarm" {
  source  = "app.terraform.io/hashi-demos-apj/cloudwatch/aws//modules/metric-alarm"
  version = "~> 5.7"

  alarm_actions       = []
  alarm_name          = local.lambda_throttle_alarm_name
  comparison_operator = "GreaterThanOrEqualToThreshold"
  dimensions = {
    FunctionName = module.application_lambda.lambda_function_name
  }
  evaluation_periods = 1
  metric_name        = "Throttles"
  namespace          = "AWS/Lambda"
  period             = 60
  statistic          = "Sum"
  threshold          = 1
}

module "dynamodb_throttle_alarm" {
  source  = "app.terraform.io/hashi-demos-apj/cloudwatch/aws//modules/metric-alarm"
  version = "~> 5.7"

  alarm_actions       = []
  alarm_name          = local.dynamodb_throttle_alarm_name
  comparison_operator = "GreaterThanOrEqualToThreshold"
  dimensions = {
    TableName = module.data_table.dynamodb_table_id
  }
  evaluation_periods = 1
  metric_name        = "ThrottledRequests"
  namespace          = "AWS/DynamoDB"
  period             = 60
  statistic          = "Sum"
  threshold          = 1
}
