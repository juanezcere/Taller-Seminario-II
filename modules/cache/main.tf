# === Security module === #
locals {
  name_prefix   = "${var.project_name}-${var.environment}"
  engine_major  = split(".", var.engine_version)[0]
  parameter_fam = "${var.engine}${local.engine_major}"
  ha_enabled    = var.nodes_quantity > 1
}

resource "random_password" "cache_password" {
  length           = 32
  special          = true
  override_special = "!&#$^<>-"
}

resource "aws_elasticache_subnet_group" "esg_cache" {
  name       = lower("${local.name_prefix}-esg-cache")
  subnet_ids = var.private_subnets_ids
  tags = {
    Name        = "${local.name_prefix}-esg-cache"
    Project     = "${var.project_name}"
    Environment = "${var.environment}"
    Workspace   = "${terraform.workspace}"
    Type        = "Private"
    ManagedBy   = "Terraform"
  }
}

# n8n (modo queue) usa Bull sobre Redis: las claves de la cola no deben
# expulsarse nunca, por eso maxmemory-policy = noeviction.
resource "aws_elasticache_parameter_group" "epg_cache" {
  name        = lower("${local.name_prefix}-${local.parameter_fam}")
  family      = local.parameter_fam
  description = "Parametros ${var.engine} of ${local.name_prefix}"
  parameter {
    name  = "maxmemory-policy"
    value = "noeviction"
  }
}


# ---------------------------------------------------------------------------
# Replication group. Para el laboratorio se usa un nodo unico; la
# persistencia ante la caida del POD de n8n la dan los snapshots diarios y
# el hecho de que Redis vive fuera del cluster K3s. Subiendo
# num_cache_clusters a 2+ se agregan replicas con failover automatico.
# ---------------------------------------------------------------------------
resource "aws_elasticache_replication_group" "cache_cluster" {
  replication_group_id       = lower("${local.name_prefix}-cache-cluster")
  description                = "Cache of n8n in ${local.name_prefix}"
  engine                     = var.engine
  engine_version             = var.engine_version
  node_type                  = var.node_type
  port                       = var.port
  parameter_group_name       = aws_elasticache_parameter_group.epg_cache.name
  num_cache_clusters         = var.nodes_quantity
  automatic_failover_enabled = local.ha_enabled
  multi_az_enabled           = local.ha_enabled
  subnet_group_name          = aws_elasticache_subnet_group.esg_cache.name
  security_group_ids         = [aws_security_group.redis.id]
  at_rest_encryption_enabled = true
  transit_encryption_enabled = true
  auth_token                 = random_password.cache_password.result
  snapshot_retention_limit   = var.snapshot_retention_limit
  snapshot_window            = var.snapshot_window
  maintenance_window         = var.maintenance_window
  auto_minor_version_upgrade = true
  apply_immediately          = true
  tags = {
    Name        = "${local.name_prefix}-cache-cluster"
    Project     = "${var.project_name}"
    Environment = "${var.environment}"
    Workspace   = "${terraform.workspace}"
    Type        = "Private"
    ManagedBy   = "Terraform"
  }
}
