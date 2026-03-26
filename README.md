# Serverless Development Stack Consumer

Terraform consumer configuration for a low-cost AWS serverless development stack deployed through HCP Terraform remote execution. This root module composes only private registry modules to provision a Lambda Function URL entrypoint, DynamoDB table, private S3 bucket, IAM role, security group, and focused CloudWatch alarms.

## Architecture Summary

- **Region:** `ap-southeast-2`
- **HCP Terraform organization:** `hashi-demos-apj`
- **Project:** `sandbox`
- **Workspace:** `sandbox_consumer_serverlessdemo-rsa`
- **Ingress:** Lambda Function URL
- **Data store:** DynamoDB on-demand table
- **Asset storage:** Private S3 bucket with TLS enforcement and public access blocks
- **Networking:** Existing default VPC and its default subnets
- **IAM:** External least-privilege Lambda execution role composed via private IAM module

## Module Inventory

| Logical Name | Source | Version | Purpose |
|--------------|--------|---------|---------|
| `application_lambda` | `app.terraform.io/hashi-demos-apj/lambda/aws` | `~> 8.1` | Lambda function, log group, and Function URL |
| `assets_bucket` | `app.terraform.io/hashi-demos-apj/s3-bucket/aws` | `~> 6.0` | Private bucket for static assets and artifacts |
| `data_table` | `app.terraform.io/hashi-demos-apj/dynamodb-table/aws` | `~> 5.2` | Application data table |
| `lambda_security_group` | `app.terraform.io/hashi-demos-apj/security-group/aws` | `~> 5.3` | Lambda ENI security group in the default VPC |
| `lambda_role` | `app.terraform.io/hashi-demos-apj/iam/aws//modules/iam-role` | `~> 6.2` | Lambda trust and inline least-privilege permissions |
| `lambda_error_alarm` | `app.terraform.io/hashi-demos-apj/cloudwatch/aws//modules/metric-alarm` | `~> 5.7` | Lambda error alarm |
| `lambda_throttle_alarm` | `app.terraform.io/hashi-demos-apj/cloudwatch/aws//modules/metric-alarm` | `~> 5.7` | Lambda throttle alarm |
| `dynamodb_throttle_alarm` | `app.terraform.io/hashi-demos-apj/cloudwatch/aws//modules/metric-alarm` | `~> 5.7` | DynamoDB throttled requests alarm |

## Security Defaults

This consumer preserves the secure defaults defined in `specs/feat-consumer-uplift/consumer-design.md`:

- S3 server-side encryption enabled
- S3 insecure transport denied and latest TLS required
- S3 public access blocked
- DynamoDB server-side encryption enabled
- Lambda Function URL defaults to `AWS_IAM`
- Least-privilege IAM permissions scoped to the bucket, table, and Lambda log group
- Provider `default_tags` applied at the root module

## Files

- `backend.tf` configures the HCP Terraform cloud block
- `providers.tf` configures the AWS provider and default tags
- `data.tf` reads the default VPC and subnets
- `locals.tf` centralizes naming and module wiring helpers
- `main.tf` contains all module and glue resource declarations
- `variables.tf` defines configurable consumer inputs
- `outputs.tf` exposes the key deployment outputs
- `terraform.auto.tfvars.example` provides a safe example input file for local customization

## Usage

1. Ensure you have access to the private registry modules in `app.terraform.io/hashi-demos-apj/...`.
2. Ensure the target HCP Terraform workspace is configured with AWS dynamic credentials and any required variable sets.
3. Copy the example values file and customize it if you want to override defaults locally:

   ```bash
   cp terraform.auto.tfvars.example terraform.auto.tfvars
   ```

4. Initialize Terraform:

   ```bash
   terraform init
   ```

5. Validate the configuration:

   ```bash
   terraform fmt -check
   terraform validate
   ```

6. Run a plan or apply through the configured HCP Terraform workflow.

## Example Inputs

See `terraform.auto.tfvars.example` for a sample configuration. The defaults are already tuned for a development sandbox, so only override values when needed.

## Key Outputs

- `lambda_function_name`
- `lambda_function_url`
- `lambda_log_group_name`
- `dynamodb_table_id`
- `dynamodb_table_arn`
- `assets_bucket_name`
- `assets_bucket_arn`
- `lambda_error_alarm_id`
- `lambda_throttle_alarm_id`
- `dynamodb_throttle_alarm_id`

## Design Reference

Implementation details, wiring decisions, and security controls are documented in:

- `specs/feat-consumer-uplift/consumer-design.md`

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.14 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | ~> 6.5 |
| <a name="requirement_random"></a> [random](#requirement\_random) | ~> 3.7 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_aws"></a> [aws](#provider\_aws) | 6.38.0 |
| <a name="provider_random"></a> [random](#provider\_random) | 3.8.1 |

## Modules

| Name | Source | Version |
|------|--------|---------|
| <a name="module_application_lambda"></a> [application\_lambda](#module\_application\_lambda) | app.terraform.io/hashi-demos-apj/lambda/aws | ~> 8.1 |
| <a name="module_assets_bucket"></a> [assets\_bucket](#module\_assets\_bucket) | app.terraform.io/hashi-demos-apj/s3-bucket/aws | ~> 6.0 |
| <a name="module_data_table"></a> [data\_table](#module\_data\_table) | app.terraform.io/hashi-demos-apj/dynamodb-table/aws | ~> 5.2 |
| <a name="module_dynamodb_throttle_alarm"></a> [dynamodb\_throttle\_alarm](#module\_dynamodb\_throttle\_alarm) | app.terraform.io/hashi-demos-apj/cloudwatch/aws//modules/metric-alarm | ~> 5.7 |
| <a name="module_lambda_error_alarm"></a> [lambda\_error\_alarm](#module\_lambda\_error\_alarm) | app.terraform.io/hashi-demos-apj/cloudwatch/aws//modules/metric-alarm | ~> 5.7 |
| <a name="module_lambda_role"></a> [lambda\_role](#module\_lambda\_role) | app.terraform.io/hashi-demos-apj/iam/aws//modules/iam-role | ~> 6.2 |
| <a name="module_lambda_security_group"></a> [lambda\_security\_group](#module\_lambda\_security\_group) | app.terraform.io/hashi-demos-apj/security-group/aws | ~> 5.3 |
| <a name="module_lambda_throttle_alarm"></a> [lambda\_throttle\_alarm](#module\_lambda\_throttle\_alarm) | app.terraform.io/hashi-demos-apj/cloudwatch/aws//modules/metric-alarm | ~> 5.7 |

## Resources

| Name | Type |
|------|------|
| [random_id.bucket_suffix](https://registry.terraform.io/providers/hashicorp/random/latest/docs/resources/id) | resource |
| [aws_caller_identity.current](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/caller_identity) | data source |
| [aws_partition.current](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/partition) | data source |
| [aws_subnets.default](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/subnets) | data source |
| [aws_vpc.default](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/vpc) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_additional_tags"></a> [additional\_tags](#input\_additional\_tags) | Optional extra tags merged into the provider default tags. | `map(string)` | `{}` | no |
| <a name="input_aws_region"></a> [aws\_region](#input\_aws\_region) | AWS deployment region. This consumer is designed only for ap-southeast-2. | `string` | `"ap-southeast-2"` | no |
| <a name="input_bucket_force_destroy"></a> [bucket\_force\_destroy](#input\_bucket\_force\_destroy) | Allow easier sandbox cleanup by permitting deletion of a non-empty S3 bucket. | `bool` | `true` | no |
| <a name="input_dynamodb_point_in_time_recovery_enabled"></a> [dynamodb\_point\_in\_time\_recovery\_enabled](#input\_dynamodb\_point\_in\_time\_recovery\_enabled) | Whether point-in-time recovery is enabled for the development DynamoDB table. | `bool` | `false` | no |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name used in tags and resource naming. Valid values are development, dev, or sandbox. | `string` | `"development"` | no |
| <a name="input_lambda_handler"></a> [lambda\_handler](#input\_lambda\_handler) | Lambda handler entrypoint in module.function form. | `string` | `"index.handler"` | no |
| <a name="input_lambda_log_retention_days"></a> [lambda\_log\_retention\_days](#input\_lambda\_log\_retention\_days) | CloudWatch Logs retention period in days for the Lambda log group. | `number` | `14` | no |
| <a name="input_lambda_memory_size"></a> [lambda\_memory\_size](#input\_lambda\_memory\_size) | Development memory allocation for the Lambda function in MB. | `number` | `256` | no |
| <a name="input_lambda_runtime"></a> [lambda\_runtime](#input\_lambda\_runtime) | Lambda runtime identifier. This consumer is designed for Python runtimes. | `string` | `"python3.12"` | no |
| <a name="input_lambda_source_path"></a> [lambda\_source\_path](#input\_lambda\_source\_path) | Local path to the Lambda source directory packaged by the private Lambda module. | `string` | `"./lambda_src"` | no |
| <a name="input_lambda_timeout"></a> [lambda\_timeout](#input\_lambda\_timeout) | Lambda timeout in seconds for the development workload. | `number` | `10` | no |
| <a name="input_lambda_url_authorization_type"></a> [lambda\_url\_authorization\_type](#input\_lambda\_url\_authorization\_type) | Lambda Function URL authorization type. Valid values are AWS\_IAM or NONE. | `string` | `"AWS_IAM"` | no |
| <a name="input_owner"></a> [owner](#input\_owner) | Owner tag applied through provider default tags for shared visibility. | `string` | `"platform-engineering"` | no |
| <a name="input_project_name"></a> [project\_name](#input\_project\_name) | Project identifier used in names and provider default tags. | `string` | `"consumer-serverless"` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_assets_bucket_arn"></a> [assets\_bucket\_arn](#output\_assets\_bucket\_arn) | S3 bucket ARN. |
| <a name="output_assets_bucket_name"></a> [assets\_bucket\_name](#output\_assets\_bucket\_name) | S3 bucket name. |
| <a name="output_dynamodb_table_arn"></a> [dynamodb\_table\_arn](#output\_dynamodb\_table\_arn) | DynamoDB table ARN. |
| <a name="output_dynamodb_table_id"></a> [dynamodb\_table\_id](#output\_dynamodb\_table\_id) | DynamoDB table name or identifier. |
| <a name="output_dynamodb_throttle_alarm_id"></a> [dynamodb\_throttle\_alarm\_id](#output\_dynamodb\_throttle\_alarm\_id) | DynamoDB throttled requests alarm identifier. |
| <a name="output_lambda_error_alarm_id"></a> [lambda\_error\_alarm\_id](#output\_lambda\_error\_alarm\_id) | Lambda error alarm identifier. |
| <a name="output_lambda_function_name"></a> [lambda\_function\_name](#output\_lambda\_function\_name) | Lambda function name. |
| <a name="output_lambda_function_url"></a> [lambda\_function\_url](#output\_lambda\_function\_url) | HTTPS Lambda Function URL endpoint. |
| <a name="output_lambda_log_group_name"></a> [lambda\_log\_group\_name](#output\_lambda\_log\_group\_name) | Lambda CloudWatch log group name. |
| <a name="output_lambda_throttle_alarm_id"></a> [lambda\_throttle\_alarm\_id](#output\_lambda\_throttle\_alarm\_id) | Lambda throttle alarm identifier. |
<!-- END_TF_DOCS -->
