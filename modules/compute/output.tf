# === Compute outputs === #

output "masters_id" {
  description = "List of IDs of the master EC2 instances."
  value       = aws_instance.ec2_master[*].id
}

output "masters_public_ip" {
  description = "List of public IP addresses assigned to the master EC2 instances."
  value       = aws_instance.ec2_master[*].public_ip
}

output "masters_private_ip" {
  description = "List of private IP addresses assigned to the master EC2 instances."
  value       = aws_instance.ec2_master[*].private_ip
}

output "workers_id" {
  description = "List of IDs of the worker EC2 instances."
  value       = aws_instance.ec2_worker[*].id
}

output "workers_public_ip" {
  description = "List of public IP addresses assigned to the worker EC2 instances."
  value       = aws_instance.ec2_worker[*].public_ip
}

output "workers_private_ip" {
  description = "List of private IP addresses assigned to the worker EC2 instances."
  value       = aws_instance.ec2_worker[*].private_ip
}
