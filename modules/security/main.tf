# === Security module === #
locals {
  name_prefix = "${var.project_name}-${var.environment}"
}

resource "aws_security_group" "sg_alb" {
  name        = "${local.name_prefix}-sg-alb"
  description = "Public traffic"
  vpc_id      = var.vpc_id
  ingress {
    cidr_blocks = ["0.0.0.0/0"]
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
  }
  egress {
    cidr_blocks = ["0.0.0.0/0"]
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
  }
  tags = {
    Name        = "${local.name_prefix}-sg-alb"
    Project     = "${var.project_name}"
    Environment = "${var.environment}"
    Workspace   = "${terraform.workspace}"
    Type        = "Public"
    ManagedBy   = "Terraform"
  }
}

resource "aws_security_group" "sg_master" {
  name        = "${local.name_prefix}-sg-master"
  description = "Traffic from K3s master instances"
  vpc_id      = var.vpc_id
  tags = {
    Name        = "${local.name_prefix}-sg-master"
    Project     = "${var.project_name}"
    Environment = "${var.environment}"
    Workspace   = "${terraform.workspace}"
    Type        = "Protected"
    ManagedBy   = "Terraform"
  }
}

resource "aws_security_group" "sg_worker" {
  name        = "${local.name_prefix}-sg-worker"
  description = "Traffic from K3s nodes instances."
  vpc_id      = var.vpc_id
  tags = {
    Name        = "${local.name_prefix}-sg-worker"
    Project     = "${var.project_name}"
    Environment = "${var.environment}"
    Workspace   = "${terraform.workspace}"
    Type        = "Protected"
    ManagedBy   = "Terraform"
  }
}

resource "aws_security_group" "sg_efs" {
  name        = "${local.name_prefix}-sg-efs"
  description = "NFS access to EFS from K3s nodes"
  vpc_id      = var.vpc_id
  tags = {
    Name        = "${local.name_prefix}-sg-efs"
    Project     = "${var.project_name}"
    Environment = "${var.environment}"
    Workspace   = "${terraform.workspace}"
    Type        = "Private"
    ManagedBy   = "Terraform"
  }
}

resource "aws_security_group" "sg_rds" {
  name        = "${local.name_prefix}-sg-rds"
  description = "Access to RDS database from K3s nodes"
  vpc_id      = var.vpc_id
  tags = {
    Name        = "${local.name_prefix}-sg-rds"
    Project     = "${var.project_name}"
    Environment = "${var.environment}"
    Workspace   = "${terraform.workspace}"
    Type        = "Private"
    ManagedBy   = "Terraform"
  }
}

resource "aws_security_group" "sg_cache" {
  name        = "${local.name_prefix}-sg-cache"
  description = "Access to redis cache from K3s nodes"
  vpc_id      = var.vpc_id
  tags = {
    Name        = "${local.name_prefix}-sg-cache"
    Project     = "${var.project_name}"
    Environment = "${var.environment}"
    Workspace   = "${terraform.workspace}"
    Type        = "Private"
    ManagedBy   = "Terraform"
  }
}


# SSH desde las IPs del administrador (necesario, entre otras cosas, para
# extraer el kubeconfig del master y usarlo en Lens).
resource "aws_security_group_rule" "ssh_admin_master" {
  type              = "ingress"
  from_port         = 22
  to_port           = 22
  protocol          = "tcp"
  cidr_blocks       = var.admin_cidr_blocks
  security_group_id = aws_security_group.sg_master.id
  description       = "SSH from administrative IPs"
}

resource "aws_security_group_rule" "ssh_admin_worker" {
  type              = "ingress"
  from_port         = 22
  to_port           = 22
  protocol          = "tcp"
  cidr_blocks       = var.admin_cidr_blocks
  security_group_id = aws_security_group.sg_worker.id
  description       = "SSH from administrative IPs"
}

# API de Kubernetes (K3s) expuesta al administrador para conectar Lens
# directamente contra el master.
resource "aws_security_group_rule" "k3s_api_admin" {
  type              = "ingress"
  from_port         = 6443
  to_port           = 6443
  protocol          = "tcp"
  cidr_blocks       = var.admin_cidr_blocks
  security_group_id = aws_security_group.sg_master.id
  description       = "API K3s (Lens) from administrative IPs"
}

# Rango de NodePort, util para exponer temporalmente servicios (p.ej. N8N)
# directamente a la IP del administrador durante pruebas de laboratorio.
resource "aws_security_group_rule" "nodeport_admin" {
  type              = "ingress"
  from_port         = 30000
  to_port           = 32767
  protocol          = "tcp"
  cidr_blocks       = var.admin_cidr_blocks
  security_group_id = aws_security_group.sg_master.id
  description       = "NodePort range from administrative IPs"
}

# Aplicacion expuesta por el LoadBalancer de K3s (balancer-service -> nginx ->
# backend-service:8000). Klipper del ServiceLB ata el puerto 8000 en el master,
# por lo que se expone publicamente para que los usuarios accedan a la app.
resource "aws_security_group_rule" "app_balancer_public" {
  type              = "ingress"
  from_port         = 8000
  to_port           = 8000
  protocol          = "tcp"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = aws_security_group.sg_master.id
  description       = "App via K3s LoadBalancer (balancer-service :8000) public"
}

# Trafico interno entre los nodos del cluster (flannel VXLAN,
# kubelet, etcd, metrics-server, etc.) se permite entre miembros del mismo
# security group.
resource "aws_security_group_rule" "nodes_internal_master" {
  type                     = "ingress"
  from_port                = 0
  to_port                  = 0
  protocol                 = "-1"
  source_security_group_id = aws_security_group.sg_master.id
  security_group_id        = aws_security_group.sg_master.id
  description              = "Internal trafic between nodes in K3s"
}

resource "aws_security_group_rule" "nodes_internal_worker" {
  type                     = "ingress"
  from_port                = 0
  to_port                  = 0
  protocol                 = "-1"
  source_security_group_id = aws_security_group.sg_worker.id
  security_group_id        = aws_security_group.sg_worker.id
  description              = "Internal trafic between nodes in K3s"
}

resource "aws_security_group_rule" "nodes_internal_worker_master" {
  type                     = "ingress"
  from_port                = 0
  to_port                  = 0
  protocol                 = "-1"
  source_security_group_id = aws_security_group.sg_worker.id
  security_group_id        = aws_security_group.sg_master.id
  description              = "Internal trafic in K3s from worker to master"
}

resource "aws_security_group_rule" "nodes_internal_master_worker" {
  type                     = "ingress"
  from_port                = 0
  to_port                  = 0
  protocol                 = "-1"
  source_security_group_id = aws_security_group.sg_master.id
  security_group_id        = aws_security_group.sg_worker.id
  description              = "Internal trafic in K3s from master to worker"
}

# NFS from K3s nodes
resource "aws_security_group_rule" "efs_nfs_from_master" {
  type                     = "ingress"
  from_port                = 2049
  to_port                  = 2049
  protocol                 = "tcp"
  source_security_group_id = aws_security_group.sg_master.id
  security_group_id        = aws_security_group.sg_efs.id
  description              = "NFS from K3s master"
}

resource "aws_security_group_rule" "efs_nfs_from_worker" {
  type                     = "ingress"
  from_port                = 2049
  to_port                  = 2049
  protocol                 = "tcp"
  source_security_group_id = aws_security_group.sg_worker.id
  security_group_id        = aws_security_group.sg_efs.id
  description              = "NFS from K3s worker"
}

# RDS Access
resource "aws_security_group_rule" "database_admin" {
  type              = "ingress"
  from_port         = 5432
  to_port           = 5432
  protocol          = "tcp"
  cidr_blocks       = var.admin_cidr_blocks
  security_group_id = aws_security_group.sg_rds.id
  description       = "Database access from administrative IPs"
}

# RDS from K3s nodes
resource "aws_security_group_rule" "rds_from_master" {
  type                     = "ingress"
  from_port                = 5432
  to_port                  = 5432
  protocol                 = "tcp"
  source_security_group_id = aws_security_group.sg_master.id
  security_group_id        = aws_security_group.sg_rds.id
  description              = "RDS from K3s master"
}

resource "aws_security_group_rule" "rds_from_worker" {
  type                     = "ingress"
  from_port                = 5432
  to_port                  = 5432
  protocol                 = "tcp"
  source_security_group_id = aws_security_group.sg_worker.id
  security_group_id        = aws_security_group.sg_rds.id
  description              = "RDS from K3s worker"
}

# Cache Access
resource "aws_security_group_rule" "cache_admin" {
  type              = "ingress"
  from_port         = 6379
  to_port           = 6379
  protocol          = "tcp"
  cidr_blocks       = var.admin_cidr_blocks
  security_group_id = aws_security_group.sg_cache.id
  description       = "Cache access from administrative IPs"
}

# Cache from K3s nodes
resource "aws_security_group_rule" "cache_from_master" {
  type                     = "ingress"
  from_port                = 6379
  to_port                  = 6379
  protocol                 = "tcp"
  source_security_group_id = aws_security_group.sg_master.id
  security_group_id        = aws_security_group.sg_cache.id
  description              = "Cache from K3s master"
}

resource "aws_security_group_rule" "cache_from_worker" {
  type                     = "ingress"
  from_port                = 6379
  to_port                  = 6379
  protocol                 = "tcp"
  source_security_group_id = aws_security_group.sg_worker.id
  security_group_id        = aws_security_group.sg_cache.id
  description              = "Cache from K3s worker"
}


# Free output
resource "aws_security_group_rule" "master_egress_all" {
  type              = "egress"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = aws_security_group.sg_master.id
  description       = "Master output without restrictions"
}

resource "aws_security_group_rule" "worker_egress_all" {
  type              = "egress"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = aws_security_group.sg_worker.id
  description       = "Worker output without restrictions"
}

resource "aws_security_group_rule" "efs_egress_all" {
  type              = "egress"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = aws_security_group.sg_efs.id
  description       = "EFS output without restrictions"
}

resource "aws_security_group_rule" "rds_egress_all" {
  type              = "egress"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = aws_security_group.sg_rds.id
  description       = "RDS output without restrictions"
}

resource "aws_security_group_rule" "cache_egress_all" {
  type              = "egress"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = aws_security_group.sg_cache.id
  description       = "Cache output without restrictions"
}
