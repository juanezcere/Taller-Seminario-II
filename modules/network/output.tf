# === Network outputs === #

output "vpc_id" {
  description = "The ID of the main VPC."
  value       = aws_vpc.vpc_main.id
}

output "vpc_cidr" {
  description = "The primary IPv4 CIDR block of the main VPC."
  value       = aws_vpc.vpc_main.cidr_block
}

output "public_subnets_ids" {
  description = "List of IDs of the public subnets."
  value       = aws_subnet.sbn_public[*].id
}

output "private_subnets_ids" {
  description = "List of IDs of the private subnets."
  value       = aws_subnet.sbn_private[*].id
}

output "availability_zones" {
  description = "List of Availability Zones used across the network subnets."
  value       = local.availability_zones
}