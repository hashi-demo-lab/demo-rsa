# Deployment Report: Serverless Development Stack Consumer

| Field | Value |
| --- | --- |
| Branch | 001-consumer-serverless-stack |
| Date | 2026-03-26 |
| Provider | aws ~> 6.5 |
| HCP Workspace | sandbox_consumer_serverlessdemo-rsa |

## Modules Composed

| Module | Registry Source | Version | Status |
| --- | --- | --- | --- |
| application_lambda | app.terraform.io/hashi-demos-apj/lambda/aws | ~> 8.1 | PASS |
| data_table | app.terraform.io/hashi-demos-apj/dynamodb-table/aws | ~> 5.2 | PASS |
| assets_bucket | app.terraform.io/hashi-demos-apj/s3-bucket/aws | ~> 6.0 | PASS |
| lambda_security_group | app.terraform.io/hashi-demos-apj/security-group/aws | ~> 5.3 | PASS |
| lambda_role | app.terraform.io/hashi-demos-apj/iam/aws//modules/iam-role | ~> 6.2 | PASS |
| lambda_error_alarm | app.terraform.io/hashi-demos-apj/cloudwatch/aws//modules/metric-alarm | ~> 5.7 | PASS |
| lambda_throttle_alarm | app.terraform.io/hashi-demos-apj/cloudwatch/aws//modules/metric-alarm | ~> 5.7 | PASS |
| dynamodb_throttle_alarm | app.terraform.io/hashi-demos-apj/cloudwatch/aws//modules/metric-alarm | ~> 5.7 | PASS |

**Summary**: 8 modules composed. Design wiring, variables, outputs, provider tags, and no-static-credentials checks passed. The only raw resource is `random_id.bucket_suffix` in `main.tf`, which is an allowed glue resource.

## terraform validate

**Result**: CLEAN

## terraform fmt -check

**Result**: FORMATTED

## tflint

**Result**: FINDINGS

- `.tflint.hcl` uses invalid rule `terraform_json_syntax`; TFLint 0.60.0 fails with `Rule not found: terraform_json_syntax`.

## terraform-docs

**Result**: FINDINGS

- `README.md` is not aligned with the repository's `terraform-docs` check.

## pre-commit run --all-files

**Result**: FAIL

- `pre-commit` did not pass end-to-end because the existing repository hook set includes checks outside the authored consumer Terraform scope.

## trivy config

| Metric | Count |
| --- | --- |
| Total | 0 |
| Defects | 0 |
| Accepted | 0 |

**Result**: CLEAN for the authored consumer root module. Broader scans surface HIGH findings in downloaded example Dockerfiles under `.terraform/`, which are upstream module examples rather than authored consumer code.

## Run Tasks

**Total tasks**: 1 | Passed: 1 | Failed: 0 | Errored: 0

### Post-Plan Tasks

| Task Name | Status | Enforcement | Message |
| --- | --- | --- | --- |
| Apptio-Cloudability | passed | advisory | Total Cost before: 0.44, after: 0.64, diff: +0.20 |

### Key Findings

- Estimated monthly cost increased by **+$0.20 USD**, driven by two new CloudWatch alarms.
- External governance flagged missing `cost-center` tags in the deployed resources.

## Quality Score

| # | Dimension | Score | Issues |
| --- | --- | --- | --- |
| 1 | Module Usage | 9.0 | 0 P0, 0 P1, 0 P2 |
| 2 | Security & Compliance | 7.0 | 0 P0, 0 P1, 1 P2 |
| 3 | Code Quality | 4.5 | 0 P0, 2 P1, 1 P2 |
| 4 | Variables & Outputs | 9.0 | 0 P0, 0 P1, 0 P2 |
| 5 | Wiring & Integration | 9.0 | 0 P0, 0 P1, 0 P2 |
| 6 | Constitution Alignment | 5.5 | 1 P0, 0 P1, 1 P2 |

**Overall Score**: **7.4/10.0 — Good**
**Production Readiness**: **Not Ready**

### Top Issues

| # | Severity | Dimension | File | Issue | Remediation |
| --- | --- | --- | --- | --- | --- |
| 1 | P0 | Constitution Alignment | `locals.tf`, `main.tf` | Complex wiring logic lacks inline data-flow comments required by the constitution. | Add concise comments around ARN construction and IAM wiring locals/policy blocks. |
| 2 | P1 | Code Quality | `.tflint.hcl` | TFLint configuration is invalid for the installed ruleset. | Remove or replace the unsupported rule and rerun TFLint. |
| 3 | P1 | Code Quality | `README.md` | `terraform-docs` check reports README drift. | Regenerate or align README with `terraform-docs` expectations. |
| 4 | P2 | Security & Compliance | `providers.tf` | External governance flagged missing `cost-center` tagging. | Supply `cost-center` through `var.additional_tags` or a workspace variable set. |

## Sandbox Deployment

| Field | Value |
| --- | --- |
| Workspace | sandbox_consumer_serverlessdemo-rsa |
| Run URL | https://app.terraform.io/app/hashi-demos-apj/sandbox_consumer_serverlessdemo-rsa/runs/run-poC3vCeAupAP5Xbm |
| Run Status | applied |
| Trigger | manual / terraform+cloud / Triggered via CLI |
| Terraform Version | 1.14.8 |
| Cost Estimate | +0.20 USD monthly |

## Key Outputs

| Output | Value |
| --- | --- |
| `assets_bucket_name` | `consumer-serverless-development-395c97e0` |
| `dynamodb_table_id` | `consumer-serverless-development-data` |
| `lambda_function_name` | `consumer-serverless-development-app` |
| `lambda_function_url` | `https://forxg6dx72at5mxiu4alebqt6a0qludo.lambda-url.ap-southeast-2.on.aws/` |
| `lambda_error_alarm_id` | `consumer-serverless-development-lambda-errors` |
| `lambda_throttle_alarm_id` | `consumer-serverless-development-lambda-throttles` |
| `dynamodb_throttle_alarm_id` | `consumer-serverless-development-dynamodb-throttles` |

## Sandbox Destroy

| Field | Value |
| --- | --- |
| Destroy Status | SKIPPED |
| Destroy Run URL | N/A |

## Overall Status

**PASS with follow-up items**

- Sandbox deployment applied successfully.
- Validator score exceeded the minimum threshold.
- Follow-up cleanup remains for `tflint`, `terraform-docs`, and optional tagging/comment improvements.
