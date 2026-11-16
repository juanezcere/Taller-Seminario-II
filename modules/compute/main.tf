# === Compute module === #
locals {
  name_prefix  = "${var.project_name}-${var.environment}"
  worker_count = var.az_count * var.worker_count
}

data "aws_ami" "al2023" {
  most_recent = true
  owners      = ["amazon"]
  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }
  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

resource "random_password" "k3s_token" {
  count   = var.az_count
  length  = 48
  special = false
}

resource "aws_instance" "ec2_master" {
  count                       = var.az_count
  ami                         = data.aws_ami.al2023.id
  instance_type               = var.master_type
  subnet_id                   = var.public_subnets_ids[count.index]
  vpc_security_group_ids      = [var.sg_master_id]
  associate_public_ip_address = true
  key_name                    = var.key_pair_name
  root_block_device {
    volume_size = var.volume_size
    volume_type = "gp3"
  }
  user_data = templatefile("${path.module}/templates/master-init.sh.tpl", {
    k3s_token    = random_password.k3s_token[count.index].result
    k3s_version  = var.k3s_version
    efs_dns_name = var.efs_dns_name
  })
  tags = {
    Name        = "${local.name_prefix}-ec2-master-${count.index}"
    Project     = "${var.project_name}"
    Environment = "${var.environment}"
    Workspace   = "${terraform.workspace}"
    Type        = "Public"
    Role        = "Master"
    ManagedBy   = "Terraform"
  }
}

resource "aws_instance" "ec2_worker" {
  count                  = local.worker_count
  ami                    = data.aws_ami.al2023.id
  instance_type          = var.worker_type
  subnet_id              = var.public_subnets_ids[count.index % var.az_count]
  vpc_security_group_ids = [var.sg_worker_id]
  key_name               = var.key_pair_name
  root_block_device {
    volume_size = var.volume_size
    volume_type = "gp3"
  }
  user_data = templatefile("${path.module}/templates/worker-init.sh.tpl", {
    k3s_token         = random_password.k3s_token[floor(count.index / var.worker_count)].result
    k3s_version       = var.k3s_version
    master_private_ip = aws_instance.ec2_master[floor(count.index / var.worker_count)].private_ip
    efs_dns_name      = var.efs_dns_name
  })
  tags = {
    Name        = "${local.name_prefix}-ec2-worker${floor(count.index / var.worker_count)}-${count.index % var.az_count}"
    Project     = "${var.project_name}"
    Environment = "${var.environment}"
    Workspace   = "${terraform.workspace}"
    Type        = "Private"
    Role        = "Worker"
    ManagedBy   = "Terraform"
  }
  depends_on = [aws_instance.ec2_master]
}
