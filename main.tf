# === Main terraform project === #

data "http" "my_public_ip" {
  url = "https://checkip.amazonaws.com"
}

locals {
  my_ip_cidr = "${chomp(data.http.my_public_ip.response_body)}/32"
  admin_cidr_blocks = distinct(concat(var.admin_cidr_blocks, [local.my_ip_cidr]))
}

module "network" {
  source          = "./modules/network"
  project_name    = var.project_name
  environment     = var.environment
  vpc_cidr        = var.vpc_cidr
  public_subnets  = var.public_subnets
  private_subnets = var.private_subnets
  az_count        = var.az_count
}

module "security" {
  source            = "./modules/security"
  project_name      = var.project_name
  environment       = var.environment
  vpc_id            = module.network.vpc_id
  admin_cidr_blocks = local.admin_cidr_blocks
}

module "storage" {
  source              = "./modules/storage"
  project_name        = var.project_name
  environment         = var.environment
  private_subnets_ids = module.network.private_subnets_ids
  security_group_id   = module.security.sg_efs_id
  performance_mode    = var.efs_performance_mode
  throughput_mode     = var.efs_throughput_mode
}

module "compute" {
  source              = "./modules/compute"
  project_name        = var.project_name
  environment         = var.environment
  aws_region          = var.aws_region
  az_count            = var.az_count
  private_subnets_ids = module.network.private_subnets_ids
  public_subnets_ids  = module.network.public_subnets_ids
  sg_master_id        = module.security.sg_master_id
  sg_worker_id        = module.security.sg_worker_id
  sg_efs_id           = module.security.sg_efs_id
  efs_dns_name        = module.storage.efs_dns_name
  key_pair_name       = var.key_pair_name
  volume_size         = var.root_volume_size
  master_type         = var.master_type
  worker_type         = var.worker_type
  k3s_version         = var.k3s_version
  worker_count        = var.worker_count
  depends_on          = [module.storage]
}

module "database" {
  source                  = "./modules/database"
  project_name            = var.project_name
  environment             = var.environment
  security_group_id       = module.security.sg_rds_id
  private_subnets_ids     = module.network.public_subnets_ids
  availability_zone       = module.network.availability_zones[0]
  engine                  = var.database_engine
  engine_version          = var.database_engine_version
  port                    = var.database_port
  username                = var.database_username
  database_name           = var.database_name
  engine_instance         = var.database_engine_instance
  storage_type            = var.database_storage_type
  allocated_storage       = var.database_allocated_storage
  max_allocated_storage   = var.database_max_allocated_storage
  backup_retention_period = var.database_backup_retention_period
  deletion_protection     = var.database_deletion_protection
  skip_final_snapshot     = var.database_skip_final_snapshot
  force_ssl               = var.database_force_ssl
  backup_window           = var.database_backup_window
  maintenance_window      = var.database_maintenance_window
}

module "cache" {
  source                   = "./modules/cache"
  project_name             = var.project_name
  environment              = var.environment
  security_group_id        = module.security.sg_cache_id
  private_subnets_ids      = module.network.public_subnets_ids
  engine                   = var.cache_engine
  engine_version           = var.cache_engine_version
  node_type                = var.cache_node_type
  nodes_quantity           = var.cache_nodes_quantity
  port                     = var.cache_port
  snapshot_retention_limit = var.cache_snapshot_retention_limit
  snapshot_window          = var.cache_snapshot_window
  maintenance_window       = var.cache_maintenance_window
}

resource "random_password" "n8n_encryption_key" {
  length  = 48
  special = false
}

/*
module "balancer" {
  source       = "./modules/balancer"
  project_name = var.project_name
  environment  = var.environment
  vpc_id       = module.network.vpc_id
  sg_alb_id    = module.security.sg_alb_id
  subnets      = module.network.public_subnets_ids
  instances    = module.compute.masters_id
}
*/
