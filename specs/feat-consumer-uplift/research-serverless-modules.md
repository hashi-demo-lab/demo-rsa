## Research: Private registry modules for the serverless consumer stack

### Recommended modules

| Component | Module source | Version | Notes |
|---|---|---|---|
| Lambda compute | `app.terraform.io/hashi-demos-apj/lambda/aws` | `~> 8.1` | Supports external IAM role, VPC attachment, CloudWatch log retention, and Lambda Function URL. |
| DynamoDB table | `app.terraform.io/hashi-demos-apj/dynamodb-table/aws` | `~> 5.2` | Supports on-demand billing, SSE, and deletion protection settings suitable for development. |
| S3 bucket | `app.terraform.io/hashi-demos-apj/s3-bucket/aws` | `~> 6.0` | Supports versioning, TLS enforcement, public access blocks, and SSE configuration. |
| Lambda security group | `app.terraform.io/hashi-demos-apj/security-group/aws` | `~> 5.3` | Supports least-privilege VPC-attached Lambda networking. |
| IAM role | `app.terraform.io/hashi-demos-apj/iam/aws//modules/iam-role` | `~> 6.2` | Supports explicit trust and inline least-privilege permissions. |
| CloudWatch alarms | `app.terraform.io/hashi-demos-apj/cloudwatch/aws//modules/metric-alarm` | `~> 5.7` | Suitable for Lambda error/throttle and DynamoDB throttle alarms. |

### Exact interfaces verified

- `lambda/aws` exposes `function_name`, `lambda_role`, `vpc_subnet_ids`, `vpc_security_group_ids`, `source_path`, `cloudwatch_logs_retention_in_days`, `create_lambda_function_url`, and `authorization_type`.
- `lambda/aws` exposes `lambda_function_name`, `lambda_function_invoke_arn`, `lambda_cloudwatch_log_group_name`, `lambda_cloudwatch_log_group_arn`, and `lambda_function_url`.
- `dynamodb-table/aws` exposes `name`, `attributes`, `hash_key`, `billing_mode`, `point_in_time_recovery_enabled`, `server_side_encryption_enabled`, and `deletion_protection_enabled`.
- `s3-bucket/aws` exposes `bucket`, `versioning`, `server_side_encryption_configuration`, `attach_deny_insecure_transport_policy`, `attach_require_latest_tls_policy`, `block_public_acls`, `block_public_policy`, `ignore_public_acls`, `restrict_public_buckets`, and `force_destroy`.
- `security-group/aws` exposes `vpc_id`, `name`, `ingress_with_cidr_blocks`, and `egress_with_cidr_blocks`.
- `iam-role` exposes `trust_policy_permissions`, `policies`, `create_inline_policy`, and `inline_policy_permissions`, plus outputs `name` and `arn`.
- `metric-alarm` exposes `alarm_name`, `metric_name`, `namespace`, `dimensions`, `comparison_operator`, `evaluation_periods`, `threshold`, `period`, `statistic`, and `alarm_actions`.

### Gap analysis

- No private registry API Gateway module was found in `hashi-demos-apj`.
- Because the consumer constitution forbids raw resources, the best module-only HTTPS entrypoint is the Lambda Function URL built into the Lambda module.
- This keeps the implementation aligned with the "private modules only" requirement, but it is a functional substitute for API Gateway rather than a true API Gateway deployment.
