# === Cache output === #

output "cache_primary_endpoint" {
  description = "The address of the primary endpoint for the cache replication group (automatically tracks the primary node after a failover)."
  value       = aws_elasticache_replication_group.cache_cluster.primary_endpoint_address
}

output "cache_reader_endpoint" {
  description = "The address of the reader endpoint for load-balancing read traffic across Redis replica nodes."
  value       = aws_elasticache_replication_group.cache_cluster.reader_endpoint_address
}

output "cache_port" {
  description = "The port number on which the cache nodes accept connections."
  value       = aws_elasticache_replication_group.cache_cluster.port
}

output "cache_password" {
  description = "The authentication token generated for accessing the cache replication group."
  value       = random_password.cache_password.result
  sensitive   = true
}
