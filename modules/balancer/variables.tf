# === Balancer variables === #

variable "project_name" {
  description = "Project name"
  type        = string
}

variable "environment" {
  description = "Environment of the project"
  default     = "dev"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID from networking"
  type        = string
}

variable "sg_alb_id" {
  description = "Security group ID of application load balancer from security"
  type        = string
}

variable "subnets" {
  description = "CIDRs list for the subnetworks"
  type        = list(string)
}

variable "instances" {
  description = "Instances list to associate to"
  type        = list(string)
}
