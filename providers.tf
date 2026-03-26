provider "aws" {
  region = var.aws_region

  default_tags {
    tags = merge(
      {
        Environment = var.environment
        ManagedBy   = "terraform"
        Owner       = var.owner
        Project     = var.project_name
      },
      var.additional_tags,
    )
  }
}
