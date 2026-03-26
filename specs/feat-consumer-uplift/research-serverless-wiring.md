## Research: Wiring and deployment recommendations

### Default VPC usage

- Resolve the default VPC with `data "aws_vpc" "default" { default = true }`.
- Resolve default subnets with `data "aws_subnets"` filtered by the default VPC ID.
- Attach the Lambda function to the default subnets and a dedicated module-created security group to satisfy the "use existing default VPC always" requirement.

### Low-cost development defaults

- Lambda memory: `256`
- Lambda timeout: `10`
- DynamoDB billing mode: `PAY_PER_REQUEST`
- DynamoDB point-in-time recovery: disabled by default for minimal cost
- S3 `force_destroy`: enabled for easier sandbox cleanup
- CloudWatch log retention: `14` days
- Alarm actions: empty by default so validation does not depend on SNS setup

### Recommended module wiring

| Source | Output | Target | Input |
|---|---|---|---|
| `data.aws_vpc.default` | `id` | `module.lambda_security_group` | `vpc_id` |
| `data.aws_subnets.default` | `ids` | `module.application_lambda` | `vpc_subnet_ids` |
| `module.lambda_security_group` | `security_group_id` | `module.application_lambda` | `vpc_security_group_ids` |
| `module.lambda_role` | `arn` | `module.application_lambda` | `lambda_role` |
| `module.assets_bucket` | `s3_bucket_name` | `module.application_lambda` | `environment_variables.ASSETS_BUCKET_NAME` |
| `module.data_table` | `dynamodb_table_id` | `module.application_lambda` | `environment_variables.TABLE_NAME` |
| `module.application_lambda` | `lambda_function_name` | `module.lambda_error_alarm` | `dimensions.FunctionName` |
| `module.application_lambda` | `lambda_function_name` | `module.lambda_throttle_alarm` | `dimensions.FunctionName` |
| `module.data_table` | `dynamodb_table_id` | `module.dynamodb_throttle_alarm` | `dimensions.TableName` |

### Implementation choice

- Use `authorization_type = "AWS_IAM"` on the Lambda Function URL so the HTTPS endpoint is not public by default.
- Use an external IAM role module so least-privilege permissions remain explicit and auditable.
- Use a `random_id` glue resource only for the globally unique S3 bucket suffix; avoid any other raw resources.
