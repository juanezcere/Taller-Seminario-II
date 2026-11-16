# === Cache variables === #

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
  description = "Security group ID for cache."
  type        = string
}

variable "private_subnets_ids" {
  description = "List of IDs of the private subnets."
  type        = list(string)
}

variable "engine" {
  description = "Engine for ElastiCache."
  type        = string
  default     = "redis"
}

variable "engine_version" {
  description = "Redis OSS version in ElastiCache."
  type        = string
  default     = "7.1"
}

variable "node_type" {
  type    = string
  default = "cache.t4g.micro"
}

variable "nodes_quantity" {
  description = "Nodes quantity (1 main + N-1 replicas)."
  type        = number
  default     = 1
  validation {
    condition     = var.nodes_quantity >= 1
    error_message = "At least 1 node is required."
  }
}

variable "port" {
  description = "Cache port."
  type        = number
  default     = 6379
}

variable "snapshot_retention_limit" {
  description = "Retention days for the snapshots. 0=disabled."
  type        = number
  default     = 7
}

variable "snapshot_window" {
  description = "The daily time range (in UTC) during which automated backups are created if automated backups are enabled (format: 'hh24:mi-hh24:mi')."
  type        = string
  default     = "03:00-04:00"
}

variable "maintenance_window" {
  description = "The weekly time range (in UTC) during which system maintenance can occur (format: 'ddd:hh24:mi-ddd:hh24:mi')."
  type        = string
  default     = "sun:05:00-sun:06:00"
}
