# === Network variables === #

variable "project_name" {
  description = "Project name."
  type        = string
}

variable "environment" {
  description = "Environment of the project."
  default     = "default"
  type        = string
}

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
