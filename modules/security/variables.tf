# === Security variables === #

variable "project_name" {
  description = "Project name."
  type        = string
}

variable "environment" {
  description = "Environment of the project."
  default     = "default"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID from networking."
  type        = string
}

variable "admin_cidr_blocks" {
  description = "CIDRs for SSH and Lens."
  default     = ["127.0.0.1/32"]
  type        = list(string)
}
