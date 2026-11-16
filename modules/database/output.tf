# === Database output === #

output "rds_endpoint" {
  description = "The connection endpoint for the RDS instance."
  value       = aws_db_instance.rds_database.endpoint
}

output "rds_port" {
  description = "The port on which the database accepts connections."
  value       = aws_db_instance.rds_database.port
}

output "rds_name" {
  description = "The name of the initial database created inside the RDS instance."
  value       = aws_db_instance.rds_database.db_name
}

output "rds_username" {
  description = "The master username for the database."
  value       = aws_db_instance.rds_database.username
}

output "rds_password" {
  description = "The master password generated for the database."
  value       = random_password.database_password.result
  sensitive   = true
}
