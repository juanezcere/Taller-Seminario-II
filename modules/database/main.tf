# === Database module === #
locals {
  name_prefix   = "${var.project_name}-${var.environment}"
  engine_major  = split(".", var.engine_version)[0]
  parameter_fam = "${var.engine}${local.engine_major}"
}

resource "random_password" "database_password" {
  length           = 32
  special          = true
  override_special = "!#$%^&*()-_=+[]{}<>:?"
}

resource "aws_db_subnet_group" "dsg_database" {
  name       = lower("${local.name_prefix}-dsg-database")
  subnet_ids = var.private_subnets_ids
  tags = {
    Name        = "${local.name_prefix}-dsg-database"
    Project     = "${var.project_name}"
    Environment = "${var.environment}"
    Workspace   = "${terraform.workspace}"
    Type        = "Private"
    ManagedBy   = "Terraform"
  }
}

resource "aws_db_parameter_group" "dpg_database" {
  name_prefix = lower("${local.name_prefix}-${local.parameter_fam}-")
  family      = local.parameter_fam
  description = "Parameters ${var.engine} of ${local.name_prefix}"
  parameter {
    name  = "rds.force_ssl"
    value = var.force_ssl ? "1" : "0"
  }
  lifecycle {
    create_before_destroy = true
  }
}

# Database
resource "aws_db_instance" "rds_database" {
  identifier                   = lower("${local.name_prefix}-rds-database")
  engine                       = var.engine
  engine_version               = var.engine_version
  auto_minor_version_upgrade   = true
  instance_class               = var.engine_instance
  allocated_storage            = var.allocated_storage
  max_allocated_storage        = var.max_allocated_storage > 0 ? var.max_allocated_storage : null
  storage_type                 = var.storage_type
  storage_encrypted            = true
  db_name                      = var.database_name
  username                     = var.username
  password                     = random_password.database_password.result
  port                         = var.port
  multi_az                     = false
  availability_zone            = var.availability_zone
  db_subnet_group_name         = aws_db_subnet_group.dsg_database.name
  vpc_security_group_ids       = [var.security_group_id]
  publicly_accessible          = true
  parameter_group_name         = aws_db_parameter_group.dpg_database.name
  backup_retention_period      = var.backup_retention_period
  backup_window                = var.backup_window
  maintenance_window           = var.maintenance_window
  copy_tags_to_snapshot        = true
  deletion_protection          = var.deletion_protection
  skip_final_snapshot          = var.skip_final_snapshot
  final_snapshot_identifier    = var.skip_final_snapshot ? null : "${local.name_prefix}-rds-database-final-snap"
  monitoring_interval          = 0
  performance_insights_enabled = false
  tags = {
    Name        = "${local.name_prefix}-rds-database"
    Project     = "${var.project_name}"
    Environment = "${var.environment}"
    Workspace   = "${terraform.workspace}"
    Type        = "Private"
    ManagedBy   = "Terraform"
  }
}
