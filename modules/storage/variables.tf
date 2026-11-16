# === Storage variables === #

variable "project_name" {
  description = "Project name."
  type        = string
}

variable "environment" {
  description = "Environment of the project."
  default     = "default"
  type        = string
}

variable "private_subnets_ids" {
  description = "Private subnets ids."
  type        = list(string)
}

variable "security_group_id" {
  description = "Security group id for EFS."
  type        = string
}

variable "performance_mode" {
  description = "Efficiency mode of EFS (generalPurpose | maxIO)."
  default     = "generalPurpose"
  type        = string
}

variable "throughput_mode" {
  description = "Throughput mode of EFS (bursting | elastic)."
  default     = "bursting"
  type        = string
}
