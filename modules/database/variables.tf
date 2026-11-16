# === Database variables === #

variable "project_name" {
  description = "Project name."
  type        = string
}

variable "environment" {
  description = "Environment of the project."
  default     = "default"
  type        = string
}

variable "security_group_id" {
  description = "Security group ID for RDS."
  type        = string
}

variable "private_subnets_ids" {
  description = "List of IDs of the private subnets."
  type        = list(string)
  validation {
    condition     = length(var.private_subnets_ids) >= 2
    error_message = "Subnet Group needs at least 2 subnets in different AZs."
  }
}

variable "availability_zone" {
  description = "AZ of RDS instance (single-AZ). Must be in a given private subnet."
  type        = string
}

variable "engine" {
  description = "Database engine."
  default     = "postgres"
  type        = string
}

variable "engine_version" {
  description = "Database engine version."
  default     = "16"
  type        = string
}

variable "port" {
  description = "Database port."
  type        = number
  default     = 5432
}

variable "username" {
  description = "Database username."
  default     = "postgres"
  type        = string
}

variable "database_name" {
  description = "Database name."
  default     = "n8n"
  type        = string
}

variable "engine_instance" {
  description = "Database engine instance class."
  default     = "db.t3.micro"
  type        = string
}

variable "storage_type" {
  description = "Database engine instance class."
  default     = "gp3"
  type        = string
}

variable "allocated_storage" {
  description = "Database engine instance allocated storage size."
  default     = 20
  type        = number
}

variable "max_allocated_storage" {
  description = "Autoscaling limit of storage (GB). (0=disabled)."
  type        = number
  default     = 50
}

variable "backup_retention_period" {
  description = "Retention days fof backups (0=disabled)."
  type        = number
  default     = 7
}

variable "deletion_protection" {
  description = "Database delete protection."
  type        = bool
  default     = false
}

variable "skip_final_snapshot" {
  description = "Take a final snapshot before destroy database."
  type        = bool
  default     = true
}

variable "force_ssl" {
  description = "Force the SSL/TLS connection usage (parameter rds.force_ssl)."
  type        = bool
  default     = true
}

variable "backup_window" {
  description = "The daily time range (in UTC) during which automated backups are created if automated backups are enabled (format: 'hh24:mi-hh24:mi')."
  type        = string
  default     = "03:00-04:00"
}

variable "maintenance_window" {
  description = "The weekly time range (in UTC) during which system maintenance can occur (format: 'ddd:hh24:mi-ddd:hh24:mi')."
  type        = string
  default     = "sun:04:30-sun:05:30"
}
