# ---------------------------------------------------------------------------------------------------------------------
# BASE CATALOG MODULE: SHARED VPC NETWORK (Cost-Conscious, ECS-Ready)
# Note: Kept in `modules/aws/shared-network` for future container workloads. Not instantiated in `live/` until needed.
# Uses free S3 & DynamoDB Gateway Endpoints and defaults to `enable_nat_gateway = false` ($0/mo idle cost).
# ---------------------------------------------------------------------------------------------------------------------

locals {
  name_prefix = "${var.environment}-${var.aws_region}-network-${var.project_name}"
  ssm_base    = "/${var.environment}/${var.aws_region}/network/${var.project_name}"
}

resource "aws_vpc" "this" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "${local.name_prefix}-vpc"
  }
}

resource "aws_internet_gateway" "this" {
  vpc_id = aws_vpc.this.id

  tags = {
    Name = "${local.name_prefix}-igw"
  }
}

resource "aws_subnet" "public" {
  count                   = length(var.public_subnet_cidrs)
  vpc_id                  = aws_vpc.this.id
  cidr_block              = var.public_subnet_cidrs[count.index]
  availability_zone       = var.availability_zones[count.index]
  map_public_ip_on_launch = true

  tags = {
    Name = "${local.name_prefix}-public-${var.availability_zones[count.index]}"
    Tier = "Public"
  }
}

resource "aws_subnet" "isolated" {
  count             = length(var.isolated_subnet_cidrs)
  vpc_id            = aws_vpc.this.id
  cidr_block        = var.isolated_subnet_cidrs[count.index]
  availability_zone = var.availability_zones[count.index]

  tags = {
    Name = "${local.name_prefix}-isolated-${var.availability_zones[count.index]}"
    Tier = "Isolated"
  }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.this.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.this.id
  }

  tags = {
    Name = "${local.name_prefix}-public-rt"
  }
}

resource "aws_route_table_association" "public" {
  count          = length(aws_subnet.public)
  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public.id
}

resource "aws_eip" "nat" {
  count  = var.enable_nat_gateway ? 1 : 0
  domain = "vpc"
}

resource "aws_nat_gateway" "this" {
  count         = var.enable_nat_gateway ? 1 : 0
  allocation_id = aws_eip.nat[0].id
  subnet_id     = aws_subnet.public[0].id
}

resource "aws_route_table" "isolated" {
  vpc_id = aws_vpc.this.id

  dynamic "route" {
    for_each = var.enable_nat_gateway ? [1] : []
    content {
      cidr_block     = "0.0.0.0/0"
      nat_gateway_id = aws_nat_gateway.this[0].id
    }
  }

  tags = {
    Name = "${local.name_prefix}-isolated-rt"
  }
}

resource "aws_route_table_association" "isolated" {
  count          = length(aws_subnet.isolated)
  subnet_id      = aws_subnet.isolated[count.index].id
  route_table_id = aws_route_table.isolated.id
}

# Free Gateway VPC Endpoints for S3 and DynamoDB
resource "aws_vpc_endpoint" "s3" {
  vpc_id            = aws_vpc.this.id
  service_name      = "com.amazonaws.${var.aws_region}.s3"
  vpc_endpoint_type = "Gateway"
  route_table_ids   = [aws_route_table.public.id, aws_route_table.isolated.id]
}

resource "aws_vpc_endpoint" "dynamodb" {
  vpc_id            = aws_vpc.this.id
  service_name      = "com.amazonaws.${var.aws_region}.dynamodb"
  vpc_endpoint_type = "Gateway"
  route_table_ids   = [aws_route_table.public.id, aws_route_table.isolated.id]
}

resource "aws_ssm_parameter" "vpc_id" {
  name        = "${local.ssm_base}/vpc_id"
  description = "Shared VPC ID for ${var.environment}"
  type        = "String"
  value       = aws_vpc.this.id
}

resource "aws_ssm_parameter" "public_subnet_ids" {
  name        = "${local.ssm_base}/public_subnet_ids"
  description = "Public Subnet IDs for ${var.environment}"
  type        = "StringList"
  value       = join(",", aws_subnet.public[*].id)
}

resource "aws_ssm_parameter" "isolated_subnet_ids" {
  name        = "${local.ssm_base}/isolated_subnet_ids"
  description = "Isolated Subnet IDs for ${var.environment}"
  type        = "StringList"
  value       = join(",", aws_subnet.isolated[*].id)
}
