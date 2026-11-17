# Main outputs

output "vpc_id" {
  description = "The ID of the main VPC."
  value       = module.network.vpc_id
}

output "efs_id" {
  description = "The ID of the main Elastic File System (EFS)."
  value       = module.storage.efs_id
}

output "efs_dns_name" {
  description = "The DNS of the main Elastic File System (EFS)."
  value       = module.storage.efs_dns_name
}

output "masters_public_ip" {
  description = "List of public IP addresses assigned to the master EC2 instances."
  value       = module.compute.masters_public_ip
}

output "workers_public_ip" {
  description = "List of public IP addresses assigned to the worker EC2 instances."
  value       = module.compute.workers_public_ip
}

output "rds_endpoint" {
  description = "The connection endpoint for the RDS instance."
  value       = module.database.rds_endpoint
}

output "rds_port" {
  description = "The connection port for the RDS instance."
  value       = module.database.rds_port
}

output "rds_username" {
  description = "The username to access to the RDS instance."
  value       = module.database.rds_username
}

output "rds_database" {
  description = "The default database name for the RDS instance."
  value       = module.database.rds_name
}

output "rds_password" {
  description = "The password of the RDS instance."
  value       = module.database.rds_password
  sensitive   = true
}

output "cache_endpoint" {
  description = "The connection endpoint for the cache instance."
  value       = module.cache.cache_primary_endpoint
}

output "cache_port" {
  description = "The connection port for the cache instance."
  value       = module.database.rds_password
  sensitive   = true
}

output "cache_password" {
  description = "The password of the cache instance."
  value       = module.cache.cache_password
  sensitive   = true
}

output "n8n_encryption_key" {
  description = "Generated n8n random password."
  value       = random_password.n8n_encryption_key.result
  sensitive   = true
}
