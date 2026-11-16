# === Compute variables === #

variable "project_name" {
  description = "Project name."
  type        = string
}

variable "environment" {
  description = "Environment of the project."
  default     = "default"
  type        = string
}

variable "aws_region" {
  description = "AWS region to create."
  type        = string
}

variable "az_count" {
  description = "Availabily zones quantity."
  default     = 2
  type        = number
}

variable "private_subnets_ids" {
  description = "Private subnets IDs."
  type        = list(string)
}

variable "public_subnets_ids" {
  description = "Public subnets IDs."
  type        = list(string)
}

variable "sg_master_id" {
  description = "Security group ID of master from security."
  type        = string
}

variable "sg_worker_id" {
  description = "Security group ID of worker from security."
  type        = string
}

variable "sg_efs_id" {
  description = "Security group ID of EFS from security."
  type        = string
}

variable "efs_dns_name" {
  description = "DNS name from storage."
  type        = string
}

variable "key_pair_name" {
  description = "Key pair name."
  type        = string
}

variable "volume_size" {
  description = "Volume size."
  default     = 30
  type        = number
}

variable "master_type" {
  description = "Master type."
  default     = "t3.large"
  type        = string
}

variable "worker_type" {
  description = "Worker type."
  default     = "t3.medium"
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
