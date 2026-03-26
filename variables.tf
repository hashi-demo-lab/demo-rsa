variable "additional_tags" {
  description = "Optional extra tags merged into the provider default tags."
  type        = map(string)
  default     = {}
}

variable "aws_region" {
  description = "AWS deployment region. This consumer is designed only for ap-southeast-2."
  type        = string
  default     = "ap-southeast-2"

  validation {
    condition     = var.aws_region == "ap-southeast-2"
    error_message = "aws_region must be ap-southeast-2."
  }
}

variable "bucket_force_destroy" {
  description = "Allow easier sandbox cleanup by permitting deletion of a non-empty S3 bucket."
  type        = bool
  default     = true
}

variable "dynamodb_point_in_time_recovery_enabled" {
  description = "Whether point-in-time recovery is enabled for the development DynamoDB table."
  type        = bool
  default     = false
}

variable "environment" {
  description = "Environment name used in tags and resource naming. Valid values are development, dev, or sandbox."
  type        = string
  default     = "development"

  validation {
    condition     = contains(["development", "dev", "sandbox"], var.environment)
    error_message = "environment must be development, dev, or sandbox."
  }
}

variable "lambda_handler" {
  description = "Lambda handler entrypoint in module.function form."
  type        = string
  default     = "index.handler"

  validation {
    condition     = strcontains(var.lambda_handler, ".")
    error_message = "lambda_handler must contain a period, such as index.handler."
  }
}

variable "lambda_log_retention_days" {
  description = "CloudWatch Logs retention period in days for the Lambda log group."
  type        = number
  default     = 14

  validation {
    condition = contains([
      1,
      3,
      5,
      7,
      14,
      30,
      60,
      90,
      120,
      150,
      180,
      365,
      400,
      545,
      731,
      1096,
      1827,
      2192,
      2557,
      2922,
      3288,
      3653,
    ], var.lambda_log_retention_days)
    error_message = "lambda_log_retention_days must be a valid CloudWatch Logs retention value."
  }
}

variable "lambda_memory_size" {
  description = "Development memory allocation for the Lambda function in MB."
  type        = number
  default     = 256

  validation {
    condition     = var.lambda_memory_size >= 128 && var.lambda_memory_size <= 1024
    error_message = "lambda_memory_size must be between 128 and 1024."
  }
}

variable "lambda_runtime" {
  description = "Lambda runtime identifier. This consumer is designed for Python runtimes."
  type        = string
  default     = "python3.12"

  validation {
    condition     = startswith(var.lambda_runtime, "python")
    error_message = "lambda_runtime must start with python."
  }
}

variable "lambda_source_path" {
  description = "Local path to the Lambda source directory packaged by the private Lambda module."
  type        = string
  default     = "./lambda_src"

  validation {
    condition     = trimspace(var.lambda_source_path) != ""
    error_message = "lambda_source_path must not be empty."
  }
}

variable "lambda_timeout" {
  description = "Lambda timeout in seconds for the development workload."
  type        = number
  default     = 10

  validation {
    condition     = var.lambda_timeout >= 3 && var.lambda_timeout <= 30
    error_message = "lambda_timeout must be between 3 and 30."
  }
}

variable "lambda_url_authorization_type" {
  description = "Lambda Function URL authorization type. Valid values are AWS_IAM or NONE."
  type        = string
  default     = "AWS_IAM"

  validation {
    condition     = contains(["AWS_IAM", "NONE"], var.lambda_url_authorization_type)
    error_message = "lambda_url_authorization_type must be AWS_IAM or NONE."
  }
}

variable "owner" {
  description = "Owner tag applied through provider default tags for shared visibility."
  type        = string
  default     = "platform-engineering"

  validation {
    condition     = length(var.owner) > 2
    error_message = "owner must be longer than 2 characters."
  }
}

variable "project_name" {
  description = "Project identifier used in names and provider default tags."
  type        = string
  default     = "consumer-serverless"

  validation {
    condition     = length(var.project_name) > 2
    error_message = "project_name must be longer than 2 characters."
  }
}
