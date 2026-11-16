# === Global providers === #

provider "aws" {
  region  = var.aws_region
  profile = var.aws_profile

  default_tags {
    tags = {
      Project     = var.project_name
      Environment = var.environment
      Workspace   = terraform.workspace
      Type        = "Public"
      ManagedBy   = "Terraform"
    }
  }
}
