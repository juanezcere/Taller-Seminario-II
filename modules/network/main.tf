# === Network module === #
# Availability zones
data "aws_availability_zones" "available_zones" {
  state = "available"
}

locals {
  availability_zones = slice(data.aws_availability_zones.available_zones.names, 0, var.az_count)
  name_prefix        = "${var.project_name}-${var.environment}"
}

# Main VPC
resource "aws_vpc" "vpc_main" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags = {
    Name        = "${local.name_prefix}-vpc-main"
    Project     = "${var.project_name}"
    Environment = "${var.environment}"
    Workspace   = "${terraform.workspace}"
    Type        = "Public"
    ManagedBy   = "Terraform"
  }
}

# SubNetworks
resource "aws_subnet" "sbn_public" {
  count                   = var.az_count
  vpc_id                  = aws_vpc.vpc_main.id
  cidr_block              = var.public_subnets[count.index]
  availability_zone       = local.availability_zones[count.index]
  map_public_ip_on_launch = true
  tags = {
    Name        = "${local.name_prefix}-sbn-public-${count.index}"
    Project     = "${var.project_name}"
    Environment = "${var.environment}"
    Workspace   = "${terraform.workspace}"
    Type        = "Public"
    ManagedBy   = "Terraform"
  }
}

resource "aws_subnet" "sbn_private" {
  count                   = var.az_count
  vpc_id                  = aws_vpc.vpc_main.id
  cidr_block              = var.private_subnets[count.index]
  availability_zone       = local.availability_zones[count.index]
  map_public_ip_on_launch = false
  tags = {
    Name        = "${local.name_prefix}-sbn-private-${count.index}"
    Project     = "${var.project_name}"
    Environment = "${var.environment}"
    Workspace   = "${terraform.workspace}"
    Type        = "Private"
    ManagedBy   = "Terraform"
  }
}

# Internet Gateway
resource "aws_internet_gateway" "igw_main" {
  vpc_id = aws_vpc.vpc_main.id
  tags = {
    Name        = "${local.name_prefix}-igw-main"
    Project     = "${var.project_name}"
    Environment = "${var.environment}"
    Workspace   = "${terraform.workspace}"
    Type        = "Public"
    ManagedBy   = "Terraform"
  }
}

/*
# Elastic IP (una por AZ, para el NAT de esa AZ)
resource "aws_eip" "eip_main" {
  count  = var.az_count
  domain = "vpc"
  tags = {
    Name        = "${local.name_prefix}-eip-main-${count.index}"
    Project     = "${var.project_name}"
    Environment = "${var.environment}"
    Workspace   = "${terraform.workspace}"
    Type        = "Public"
    ManagedBy   = "Terraform"
  }
  depends_on = [
    aws_internet_gateway.igw_main
  ]
}

# NAT Gateway (uno por AZ en su subnet publica, evita trafico cross-AZ)
resource "aws_nat_gateway" "ngw_main" {
  count             = var.az_count
  allocation_id     = aws_eip.eip_main[count.index].id
  subnet_id         = aws_subnet.sbn_public[count.index].id
  connectivity_type = "public"
  tags = {
    Name        = "${local.name_prefix}-ngw-main-${count.index}"
    Project     = "${var.project_name}"
    Environment = "${var.environment}"
    Workspace   = "${terraform.workspace}"
    Type        = "Protected"
    ManagedBy   = "Terraform"
  }
  depends_on = [
    aws_eip.eip_main
  ]
}
*/

# ACL
resource "aws_network_acl" "acl_main" {
  vpc_id = aws_vpc.vpc_main.id
  subnet_ids = concat(
    aws_subnet.sbn_public[*].id,
    aws_subnet.sbn_private[*].id
  )
  ingress {
    protocol   = "-1"
    rule_no    = 100
    action     = "allow"
    cidr_block = "0.0.0.0/0"
    from_port  = 0
    to_port    = 0
  }
  egress {
    protocol   = "-1"
    rule_no    = 100
    action     = "allow"
    cidr_block = "0.0.0.0/0"
    from_port  = 0
    to_port    = 0
  }
  tags = {
    Name        = "${local.name_prefix}-acl-main"
    Project     = "${var.project_name}"
    Environment = "${var.environment}"
    Workspace   = "${terraform.workspace}"
    Type        = "Public"
    ManagedBy   = "Terraform"
  }
}

# Route tables
resource "aws_route_table" "rt_public" {
  vpc_id = aws_vpc.vpc_main.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw_main.id
  }
  tags = {
    Name        = "${local.name_prefix}-rt-public"
    Project     = "${var.project_name}"
    Environment = "${var.environment}"
    Workspace   = "${terraform.workspace}"
    Type        = "Public"
    ManagedBy   = "Terraform"
  }
}

/*
resource "aws_route_table" "rt_private" {
  count  = var.az_count
  vpc_id = aws_vpc.vpc_main.id
  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.ngw_main[count.index].id
  }
  tags = {
    Name        = "${local.name_prefix}-rt-private-${count.index}"
    Project     = "${var.project_name}"
    Environment = "${var.environment}"
    Workspace   = "${terraform.workspace}"
    Type        = "Private"
    ManagedBy   = "Terraform"
  }
}
*/

resource "aws_route_table_association" "rta_public" {
  count          = var.az_count
  subnet_id      = aws_subnet.sbn_public[count.index].id
  route_table_id = aws_route_table.rt_public.id
}

/*
resource "aws_route_table_association" "rta_private" {
  count          = var.az_count
  subnet_id      = aws_subnet.sbn_private[count.index].id
  route_table_id = aws_route_table.rt_private[count.index].id
}
*/
