# === Balancer outputs === #

output "alb_dns_name" {
  value = "http://${aws_lb.main_alb.dns_name}"
}
