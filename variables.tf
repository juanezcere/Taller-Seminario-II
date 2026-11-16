# === Global variables === #

# AWS
variable "aws_region" {
  description = "AWS region."
  default     = "us-east-1"
  type        = string
}

variable "aws_profile" {
  description = "AWS profile."
  type        = string
}


# Project
variable "project_name" {
  description = "Project name."
  type        = string
}

variable "environment" {
  description = "Environment of the project."
  default     = "default"
  type        = string
}


# Network
variable "vpc_cidr" {
  description = "CIDR range for the VPC."
  default     = "192.168.0.0/24"
  type        = string
}

variable "public_subnets" {
  description = "CIDRs list for the public subnetworks."
  default     = ["192.168.0.0/26", "192.168.0.64/26"]
  type        = list(string)
}

variable "private_subnets" {
  description = "CIDRs list for the private subnetworks."
  default     = ["192.168.0.128/26", "192.168.0.192/26"]
  type        = list(string)
}

variable "az_count" {
  description = "Availabily zones quantity."
  default     = 2
  type        = number
}


# Security
variable "admin_cidr_blocks" {
  description = "CIDRs for SSH and Lens."
  default     = ["186.121.31.132/32"]
  type        = list(string)
}

variable "key_pair_name" {
  description = "Key pair name."
  default     = "KP-SeminarioII"
  type        = string
}

variable "ssh_private_key_path" {
  description = "Path to file .pem of Key Pair."
  default     = "./environments/KP-SeminarioII.pem"
  type        = string
}


# Storage
variable "efs_performance_mode" {
  description = "Efficiency mode of EFS (generalPurpose | maxIO)."
  default     = "generalPurpose"
  type        = string
}

variable "efs_throughput_mode" {
  description = "Throughput mode of EFS (bursting | elastic)."
  default     = "bursting"
  type        = string
}


# Compute
variable "root_volume_size" {
  description = "Volume size."
  default     = 30
  type        = number
}

variable "master_type" {
  description = "Master type."
  default     = "t3.medium"
  type        = string
}

variable "worker_type" {
  description = "Worker type."
  default     = "t3.large"
  type        = string
}

variable "k3s_version" {
  description = "K3S version."
  default     = ""
  type        = string
}

variable "worker_count" {
  description = "Workers quantity."
  default     = 2
  type        = number
}


# Database
variable "database_engine" {
  description = "Database engine."
  default     = "postgres"
  type        = string
}

variable "database_engine_version" {
  description = "Database engine version."
  default     = "16"
  type        = string
}

variable "database_port" {
  description = "Database port."
  type        = number
  default     = 5432
}

variable "database_username" {
  description = "Database username."
  default     = "postgres"
  type        = string
}

variable "database_name" {
  description = "Database name."
  default     = "n8n"
  type        = string
}

variable "database_engine_instance" {
  description = "Database engine instance class."
  default     = "db.t3.micro"
  type        = string
}

variable "database_storage_type" {
  description = "Database engine instance class."
  default     = "gp3"
  type        = string
}

variable "database_allocated_storage" {
  description = "Database engine instance allocated storage size."
  default     = 20
  type        = number
}

variable "database_max_allocated_storage" {
  description = "Autoscaling limit of storage (GB). (0=disabled)."
  type        = number
  default     = 50
}

variable "database_backup_retention_period" {
  description = "Retention days fof backups (0=disabled)."
  type        = number
  default     = 7
}

variable "database_deletion_protection" {
  description = "Database delete protection."
  type        = bool
  default     = false
}

variable "database_skip_final_snapshot" {
  description = "Take a final snapshot before destroy database."
  type        = bool
  default     = true
}

variable "database_force_ssl" {
  description = "Force the SSL/TLS connection usage (parameter rds.force_ssl)."
  type        = bool
  default     = true
}

variable "database_backup_window" {
  description = "The daily time range (in UTC) during which automated backups are created if automated backups are enabled (format: 'hh24:mi-hh24:mi')."
  type        = string
  default     = "03:00-04:00"
}

variable "database_maintenance_window" {
  description = "The weekly time range (in UTC) during which system maintenance can occur (format: 'ddd:hh24:mi-ddd:hh24:mi')."
  type        = string
  default     = "sun:04:30-sun:05:30"
}


# Cache
variable "cache_engine" {
  description = "Engine for ElastiCache."
  type        = string
  default     = "redis"
}

variable "cache_engine_version" {
  description = "Redis OSS version in ElastiCache."
  type        = string
  default     = "7.1"
}

variable "cache_node_type" {
  type    = string
  default = "cache.t4g.micro"
}

variable "cache_nodes_quantity" {
  description = "Nodes quantity (1 main + N-1 replicas)."
  type        = number
  default     = 1
  validation {
    condition     = var.cache_nodes_quantity >= 1
    error_message = "At least 1 node is required."
  }
}

variable "cache_port" {
  description = "Cache port."
  type        = number
  default     = 6379
}

variable "cache_snapshot_retention_limit" {
  description = "Retention days for the snapshots. 0=disabled."
  type        = number
  default     = 7
}

variable "cache_snapshot_window" {
  description = "The daily time range (in UTC) during which automated backups are created if automated backups are enabled (format: 'hh24:mi-hh24:mi')."
  type        = string
  default     = "03:00-04:00"
}

variable "cache_maintenance_window" {
  description = "The weekly time range (in UTC) during which system maintenance can occur (format: 'ddd:hh24:mi-ddd:hh24:mi')."
  type        = string
  default     = "sun:05:00-sun:06:00"
}
