# === Balancer mdoule === #
locals {
  name_prefix = "${var.project_name}-${var.environment}"
}

resource "aws_lb" "main_alb" {
  name                       = "${var.project_name}-alb-main"
  internal                   = false
  load_balancer_type         = "application"
  security_groups            = [var.sg_alb_id]
  subnets                    = var.subnets
  enable_deletion_protection = false
  tags = {
    Name        = "${local.name_prefix}-alb-main"
    Project     = "${var.project_name}"
    Environment = "${var.environment}"
    Workspace   = "${terraform.workspace}"
    Type        = "Public"
    ManagedBy   = "Terraform"
  }
}

# Target group
resource "aws_lb_target_group" "tg_web" {
  name     = "${var.project_name}-tg-web"
  vpc_id   = var.vpc_id
  protocol = "HTTP"
  port     = 80
  health_check {
    enabled             = true
    path                = "/"
    protocol            = "HTTP"
    port                = "traffic-port"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 2
    matcher             = "304"
  }
  tags = {
    Name        = "${local.name_prefix}-tg-web"
    Project     = "${var.project_name}"
    Environment = "${var.environment}"
    Workspace   = "${terraform.workspace}"
    Type        = "Protected"
    ManagedBy   = "Terraform"
  }
}

# Listener
resource "aws_lb_listener" "http_listener" {
  load_balancer_arn = aws_lb.main_alb.arn
  protocol          = "HTTP"
  port              = 80
  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.tg_web.arn
  }
}

resource "aws_lb_target_group_attachment" "web_attach" {
  count            = length(var.instances)
  target_group_arn = aws_lb_target_group.tg_web.arn
  target_id        = var.instances[count.index]
  port             = 80
}
