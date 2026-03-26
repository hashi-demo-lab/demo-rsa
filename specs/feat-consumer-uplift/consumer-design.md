# Consumer Design: Serverless Development Stack

**Branch**: 001-consumer-serverless-stack
**Date**: 2026-03-26
**Status**: Implementing
**Provider**: aws ~> 6.5
**Terraform**: >= 1.14
**HCP Terraform Org**: hashi-demos-apj

---

## Table of Contents

1. [Purpose & Requirements](#1-purpose--requirements)
2. [Module Selection & Architecture](#2-module-selection--architecture)
3. [Module Wiring](#3-module-wiring)
4. [Security Controls](#4-security-controls)
5. [Implementation Checklist](#5-implementation-checklist)
6. [Open Questions](#6-open-questions)

---

## 1. Purpose & Requirements

This deployment provisions a low-cost development serverless application stack in `ap-southeast-2` for sandbox validation in HCP Terraform. It provides an HTTPS Lambda entrypoint, DynamoDB-backed data storage, private S3 static asset storage, observability, and least-privilege IAM by composing existing private registry modules rather than authoring AWS resources directly.

**Scope boundary**: Production hardening, custom domains, DNS records, CI/CD integration, and a true API Gateway deployment are out of scope for this consumer because the private registry namespace does not currently expose an API Gateway module and raw resources are prohibited by the consumer constitution.

### Requirements

**Functional requirements**

- Provision a Lambda-based HTTPS application entrypoint by composing only private registry modules.
- Provision a DynamoDB table for application data storage.
- Provision a private S3 bucket for static assets and application artifacts.
- Provision CloudWatch logs and alarms for Lambda and DynamoDB observability.
- Provision IAM role composition with least-privilege access to the DynamoDB table, S3 bucket, and Lambda log group.
- Use the existing default VPC in `ap-southeast-2` for VPC-aware application components.
- Target HCP Terraform organization `hashi-demos-apj`, project `sandbox`, and workspace `sandbox_consumer_serverlessdemo-rsa`.

**Non-functional requirements**

- Keep development cost low by preferring on-demand/serverless defaults and avoiding always-on infrastructure.
- Use Terraform consumer composition only; no raw AWS resources are allowed other than permitted glue resources.
- Preserve secure defaults for encryption, public access blocking, TLS enforcement, and IAM scoping.
- Use HCP Terraform remote execution with provider configuration suitable for dynamic credentials.
- Keep the deployment simple to validate and easy to destroy after sandbox testing.

---

## 2. Module Selection & Architecture

### Architectural Decisions

**Module-only serverless ingress**: Use the private Lambda module with Lambda Function URL enabled as the HTTPS application entrypoint.
*Rationale*: The private registry namespace contains the required Lambda, S3, DynamoDB, IAM, security-group, and CloudWatch modules, but no API Gateway module. Lambda Function URL is the closest module-native ingress option and preserves the "no raw resources" constraint while still delivering a callable HTTPS endpoint.
*Rejected*: Raw `aws_apigatewayv2_*` resources were rejected because the user explicitly required private registry module composition only. ALB was rejected because it is more expensive than needed for a development serverless stack and still would not satisfy the API Gateway requirement directly.

**Default VPC attachment**: Attach the Lambda function to the existing default VPC subnets with a dedicated security group module.
*Rationale*: The user explicitly required use of the existing default VPC. Using data sources for the default VPC and subnets satisfies that requirement without creating networking infrastructure.
*Rejected*: Creating a new VPC was rejected because it adds cost and violates the requirement. Keeping Lambda entirely out of the VPC was rejected because it would not honour the "use existing default VPC always" direction.

**External least-privilege IAM role**: Create the Lambda execution role with the private IAM role submodule and pass the resulting ARN into the Lambda module.
*Rationale*: This keeps trust policy and data-plane access explicit, auditable, and narrowly scoped to the table ARN, bucket ARN, and log group ARN pattern.
*Rejected*: Allowing the Lambda module to create its own broader role was rejected because it hides policy composition and makes least-privilege review harder.

**Low-cost observability**: Enable Lambda log retention and add focused CloudWatch alarms for Lambda errors, Lambda throttles, and DynamoDB throttled requests.
*Rationale*: This covers the core operational failure signals with minimal recurring cost and no additional notification infrastructure.
*Rejected*: Dashboards and SNS fan-out were rejected because they add complexity and are not required for sandbox validation.

### Module Inventory

| Module | Registry Source | Version | Purpose | Conditional | Key Inputs | Key Outputs |
|--------|---------------|---------|---------|-------------|------------|-------------|
| application_lambda | `app.terraform.io/hashi-demos-apj/lambda/aws` | `~> 8.1` | Lambda compute, log group, and HTTPS function URL | always | `function_name`, `lambda_role`, `source_path`, `vpc_subnet_ids`, `vpc_security_group_ids`, `cloudwatch_logs_retention_in_days`, `create_lambda_function_url`, `authorization_type` | `lambda_function_name`, `lambda_function_url`, `lambda_cloudwatch_log_group_name`, `lambda_cloudwatch_log_group_arn` |
| data_table | `app.terraform.io/hashi-demos-apj/dynamodb-table/aws` | `~> 5.2` | Application data storage | always | `name`, `attributes`, `hash_key`, `billing_mode`, `server_side_encryption_enabled`, `point_in_time_recovery_enabled`, `deletion_protection_enabled` | `dynamodb_table_id`, `dynamodb_table_arn` |
| assets_bucket | `app.terraform.io/hashi-demos-apj/s3-bucket/aws` | `~> 6.0` | Private static asset and artifact bucket | always | `bucket`, `versioning`, `server_side_encryption_configuration`, `attach_deny_insecure_transport_policy`, `attach_require_latest_tls_policy`, public access block flags, `force_destroy` | `s3_bucket_name`, `s3_bucket_arn`, `s3_bucket_bucket_regional_domain_name` |
| lambda_security_group | `app.terraform.io/hashi-demos-apj/security-group/aws` | `~> 5.3` | Default VPC security group for Lambda ENIs | always | `vpc_id`, `name`, `ingress_with_cidr_blocks`, `egress_with_cidr_blocks` | `security_group_id`, `security_group_arn` |
| lambda_role | `app.terraform.io/hashi-demos-apj/iam/aws//modules/iam-role` | `~> 6.2` | Lambda trust policy and inline least-privilege permissions | always | `name`, `trust_policy_permissions`, `create_inline_policy`, `inline_policy_permissions` | `name`, `arn` |
| lambda_error_alarm | `app.terraform.io/hashi-demos-apj/cloudwatch/aws//modules/metric-alarm` | `~> 5.7` | Alarm for Lambda errors | always | `alarm_name`, `metric_name`, `namespace`, `dimensions`, `comparison_operator`, `evaluation_periods`, `threshold` | `cloudwatch_metric_alarm_id` |
| lambda_throttle_alarm | `app.terraform.io/hashi-demos-apj/cloudwatch/aws//modules/metric-alarm` | `~> 5.7` | Alarm for Lambda throttles | always | `alarm_name`, `metric_name`, `namespace`, `dimensions`, `comparison_operator`, `evaluation_periods`, `threshold` | `cloudwatch_metric_alarm_id` |
| dynamodb_throttle_alarm | `app.terraform.io/hashi-demos-apj/cloudwatch/aws//modules/metric-alarm` | `~> 5.7` | Alarm for DynamoDB throttled requests | always | `alarm_name`, `metric_name`, `namespace`, `dimensions`, `comparison_operator`, `evaluation_periods`, `threshold` | `cloudwatch_metric_alarm_id` |

### Glue Resources

| Resource Type | Logical Name | Purpose | Depends On |
|---------------|-------------|---------|------------|
| `random_id` | `bucket_suffix` | Ensure globally unique S3 bucket naming without introducing non-module infrastructure | -- |

### Workspace Configuration

| Setting | Value | Notes |
|---------|-------|-------|
| Organization | `hashi-demos-apj` | HCP Terraform organization |
| Workspace | `sandbox_consumer_serverlessdemo-rsa` | Target sandbox workspace |
| Project | `sandbox` | HCP Terraform project |
| Execution Mode | Remote | HCP Terraform managed |
| Terraform Version | `>= 1.14` | Pinned in `versions.tf` |
| Variable Sets | shared AWS dynamic credentials, standard tags | Managed outside the repo |
| VCS Connection | `hashi-demo-lab/demo-rsa` | Feature branch PR workflow |

---

## 3. Module Wiring

### Wiring Diagram

```text
data.aws_vpc.default.id              ──→ module.lambda_security_group.vpc_id
data.aws_subnets.default.ids         ──→ module.application_lambda.vpc_subnet_ids
module.lambda_security_group.security_group_id
                                    ──→ module.application_lambda.vpc_security_group_ids
module.lambda_role.arn               ──→ module.application_lambda.lambda_role
module.assets_bucket.s3_bucket_name  ──→ module.application_lambda.environment_variables.ASSETS_BUCKET_NAME
module.data_table.dynamodb_table_id  ──→ module.application_lambda.environment_variables.TABLE_NAME
module.application_lambda.lambda_function_name
                                    ──→ module.lambda_error_alarm.dimensions.FunctionName
module.application_lambda.lambda_function_name
                                    ──→ module.lambda_throttle_alarm.dimensions.FunctionName
module.data_table.dynamodb_table_id  ──→ module.dynamodb_throttle_alarm.dimensions.TableName
module.assets_bucket.s3_bucket_arn   ──→ module.lambda_role.inline_policy_permissions.resources
module.data_table.dynamodb_table_arn ──→ module.lambda_role.inline_policy_permissions.resources
```

### Wiring Table

| Source Module | Output | Target Module | Input | Type | Transformation |
|--------------|--------|--------------|-------|------|----------------|
| `data.aws_vpc.default` | `id` | `lambda_security_group` | `vpc_id` | `string` | direct |
| `data.aws_subnets.default` | `ids` | `application_lambda` | `vpc_subnet_ids` | `list(string)` | `tolist()` |
| `lambda_security_group` | `security_group_id` | `application_lambda` | `vpc_security_group_ids` | `list(string)` | wrap in single-item list |
| `lambda_role` | `arn` | `application_lambda` | `lambda_role` | `string` | direct |
| `assets_bucket` | `s3_bucket_name` | `application_lambda` | `environment_variables.ASSETS_BUCKET_NAME` | `string` | direct |
| `data_table` | `dynamodb_table_id` | `application_lambda` | `environment_variables.TABLE_NAME` | `string` | direct |
| `application_lambda` | `lambda_function_name` | `lambda_error_alarm` | `dimensions.FunctionName` | `string` | direct |
| `application_lambda` | `lambda_function_name` | `lambda_throttle_alarm` | `dimensions.FunctionName` | `string` | direct |
| `data_table` | `dynamodb_table_id` | `dynamodb_throttle_alarm` | `dimensions.TableName` | `string` | direct |
| `assets_bucket` | `s3_bucket_arn` | `lambda_role` | `inline_policy_permissions.s3_access.resources` | `list(string)` | append `/*` object ARN |
| `data_table` | `dynamodb_table_arn` | `lambda_role` | `inline_policy_permissions.dynamodb_access.resources` | `list(string)` | direct |

### Provider Configuration

```hcl
provider "aws" {
  region = var.aws_region

  default_tags {
    tags = merge(
      {
        Project     = var.project_name
        Environment = var.environment
        ManagedBy   = "terraform"
        Owner       = var.owner
      },
      var.additional_tags
    )
  }
}
```

### Variables

| Variable | Type | Required | Default | Validation | Sensitive | Description |
|----------|------|----------|---------|------------|-----------|-------------|
| `aws_region` | `string` | No | `ap-southeast-2` | must equal `ap-southeast-2` | No | AWS deployment region |
| `environment` | `string` | No | `development` | must be `development`, `dev`, or `sandbox` | No | Environment tag and naming suffix |
| `project_name` | `string` | No | `consumer-serverless` | length > 2 | No | Project identifier used in names and tags |
| `owner` | `string` | No | `platform-engineering` | length > 2 | No | Owner tag for shared visibility |
| `additional_tags` | `map(string)` | No | `{}` | -- | No | Optional extra tags merged into default tags |
| `lambda_source_path` | `string` | No | `./lambda_src` | path string must be non-empty | No | Local source directory packaged by the Lambda module |
| `lambda_runtime` | `string` | No | `python3.12` | must start with `python` | No | Lambda runtime |
| `lambda_handler` | `string` | No | `index.handler` | must contain `.` | No | Lambda entrypoint |
| `lambda_memory_size` | `number` | No | `256` | between `128` and `1024` | No | Development memory allocation |
| `lambda_timeout` | `number` | No | `10` | between `3` and `30` | No | Lambda timeout in seconds |
| `lambda_log_retention_days` | `number` | No | `14` | must be a valid CloudWatch retention value | No | Lambda log retention |
| `lambda_url_authorization_type` | `string` | No | `AWS_IAM` | must be `AWS_IAM` or `NONE` | No | Lambda Function URL auth mode |
| `bucket_force_destroy` | `bool` | No | `true` | -- | No | Enable easier sandbox cleanup for S3 |
| `dynamodb_point_in_time_recovery_enabled` | `bool` | No | `false` | -- | No | Optional PITR for development data |

### Outputs

| Output | Type | Source | Description |
|--------|------|--------|-------------|
| `lambda_function_name` | `string` | `module.application_lambda.lambda_function_name` | Lambda function name |
| `lambda_function_url` | `string` | `module.application_lambda.lambda_function_url` | HTTPS function URL endpoint |
| `lambda_log_group_name` | `string` | `module.application_lambda.lambda_cloudwatch_log_group_name` | Lambda CloudWatch log group |
| `dynamodb_table_id` | `string` | `module.data_table.dynamodb_table_id` | DynamoDB table name/id |
| `dynamodb_table_arn` | `string` | `module.data_table.dynamodb_table_arn` | DynamoDB table ARN |
| `assets_bucket_name` | `string` | `module.assets_bucket.s3_bucket_name` | S3 bucket name |
| `assets_bucket_arn` | `string` | `module.assets_bucket.s3_bucket_arn` | S3 bucket ARN |
| `lambda_error_alarm_id` | `string` | `module.lambda_error_alarm.cloudwatch_metric_alarm_id` | Lambda error alarm identifier |
| `lambda_throttle_alarm_id` | `string` | `module.lambda_throttle_alarm.cloudwatch_metric_alarm_id` | Lambda throttle alarm identifier |
| `dynamodb_throttle_alarm_id` | `string` | `module.dynamodb_throttle_alarm.cloudwatch_metric_alarm_id` | DynamoDB throttle alarm identifier |

---

## 4. Security Controls

| Control | Enforcement | Module Config | Reference |
|---------|-------------|---------------|-----------|
| Encryption at rest | Enabled for S3 and DynamoDB; Lambda logs remain in CloudWatch with AWS-managed encryption | `module.assets_bucket: server_side_encryption_configuration`, `module.data_table: server_side_encryption_enabled = true` | CIS AWS 3.1, AWS Well-Architected SEC02-BP01 |
| Encryption in transit | Enforce HTTPS/TLS for S3 access and use HTTPS-only Lambda Function URL | `module.assets_bucket: attach_deny_insecure_transport_policy = true`, `attach_require_latest_tls_policy = true`; `module.application_lambda: create_lambda_function_url = true` | CIS AWS 3.2, AWS Well-Architected SEC09-BP01 |
| Public access | Block public S3 access and default Lambda URL auth to `AWS_IAM` | `module.assets_bucket: block_public_acls = true`, `block_public_policy = true`, `ignore_public_acls = true`, `restrict_public_buckets = true`; `module.application_lambda: authorization_type = "AWS_IAM"` | CIS AWS 2.1.5, AWS Well-Architected SEC03-BP02 |
| IAM least privilege | Use explicit trust policy and inline permissions limited to the table ARN, bucket ARN/object ARN, and log group ARN pattern | `module.lambda_role: trust_policy_permissions`, `create_inline_policy = true`, `inline_policy_permissions` | CIS AWS 1.22, AWS Well-Architected SEC01-BP02 |
| Logging | Retain Lambda logs and emit focused service alarms | `module.application_lambda: cloudwatch_logs_retention_in_days`; metric alarms for Lambda and DynamoDB | CIS AWS 4.1, AWS Well-Architected OPS08-BP01 |
| Tagging | Apply required tags through provider `default_tags` and module tags | `provider.aws.default_tags`, module `tags` inputs | AWS Well-Architected COST01-BP02 |

---

## 5. Implementation Checklist

- [x] **A: Scaffold** -- Create `versions.tf`, `backend.tf`, `providers.tf`, `data.tf`, `locals.tf`, `variables.tf`, `outputs.tf`, and `lambda_src/index.py` using the deployment interface and workspace settings from this design.
- [x] **B: Core modules** -- Create `main.tf` with `assets_bucket`, `data_table`, `lambda_role`, `lambda_security_group`, and `application_lambda` module calls using required inputs and development defaults.
- [x] **C: Supporting modules** -- Extend `main.tf` with `lambda_error_alarm`, `lambda_throttle_alarm`, and `dynamodb_throttle_alarm` module calls.
- [x] **D: Wiring** -- Finalize locals, environment variable passthrough, IAM policy resource lists, and all output references so the module wiring matches Section 3 exactly.
- [x] **E: Polish** -- Create `README.md` and `terraform.auto.tfvars.example`, run formatting and validation, and mark all completed checklist items in this design.

---

## 6. Open Questions

- None. The missing API Gateway private module was resolved by choosing the Lambda Function URL capability in the private Lambda module to preserve the "modules only" constraint.
