# === Security outputs === #

output "sg_alb_id" {
  description = "The ID of the security group for the Application Load Balancer (ALB)."
  value       = aws_security_group.sg_alb.id
}

output "sg_master_id" {
  description = "The ID of the security group for the master nodes."
  value       = aws_security_group.sg_master.id
}

output "sg_worker_id" {
  description = "The ID of the security group for the worker nodes."
  value       = aws_security_group.sg_worker.id
}

output "sg_efs_id" {
  description = "The ID of the security group for the Elastic File System (EFS)."
  value       = aws_security_group.sg_efs.id
}

output "sg_rds_id" {
  description = "The ID of the security group for the RDS database instances."
  value       = aws_security_group.sg_rds.id
}

output "sg_cache_id" {
  description = "The ID of the security group for the cache cluster."
  value       = aws_security_group.sg_cache.id
}
