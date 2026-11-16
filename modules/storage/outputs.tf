# === Storage outputs === #

output "efs_id" {
  description = "The ID of the main Elastic File System (EFS)."
  value       = aws_efs_file_system.efs_main.id
}

output "efs_dns_name" {
  description = "The DNS name for mounting the main Elastic File System (EFS)."
  value       = "${aws_efs_file_system.efs_main.id}.efs.${data.aws_region.current.region}.amazonaws.com"
}
