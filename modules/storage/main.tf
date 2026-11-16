# === Storage module === #
data "aws_region" "current" {}

locals {
  name_prefix = "${var.project_name}-${var.environment}"
}

resource "aws_efs_file_system" "efs_main" {
  creation_token   = "${local.name_prefix}-efs-main"
  performance_mode = var.performance_mode
  throughput_mode  = var.throughput_mode
  encrypted        = true
  tags = {
    Name        = "${local.name_prefix}-efs-main"
    Project     = "${var.project_name}"
    Environment = "${var.environment}"
    Workspace   = "${terraform.workspace}"
    Type        = "Private"
    ManagedBy   = "Terraform"
  }
}

resource "aws_efs_mount_target" "efs_mount" {
  count           = length(var.private_subnets_ids)
  file_system_id  = aws_efs_file_system.efs_main.id
  subnet_id       = var.private_subnets_ids[count.index]
  security_groups = [var.security_group_id]
}
