resource "aws_vpc" "this" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true
  tags = { Name = "${var.name}-vpc" }
}

data "aws_availability_zones" "available" {}

# --------------------
# Public Subnets
# --------------------
resource "aws_subnet" "public" {
  for_each = var.public_subnets

  vpc_id                  = aws_vpc.this.id
  cidr_block              = each.value
  availability_zone       = data.aws_availability_zones.available.names[tonumber(regex("[0-9]+$", each.key))]
  map_public_ip_on_launch = true

  tags = { Name = "${var.name}-${each.key}" }
}

# --------------------
# Private Subnets
# --------------------
resource "aws_subnet" "private" {
  for_each = var.private_subnets

  vpc_id            = aws_vpc.this.id
  cidr_block        = each.value
  availability_zone = data.aws_availability_zones.available.names[tonumber(regex("[0-9]+$", each.key))]

  tags = { Name = "${var.name}-${each.key}" }
}

# --------------------
# Internet Gateway (for public subnets)
# --------------------
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.this.id
  tags   = { Name = "${var.name}-igw" }
}

# --------------------
# Public Route Table
# --------------------
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.this.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = { Name = "${var.name}-public-rt" }
}

resource "aws_route_table_association" "public_assoc" {
  for_each       = aws_subnet.public
  subnet_id      = each.value.id
  route_table_id = aws_route_table.public.id
}

# --------------------
# NAT Gateways (one per public subnet)
# --------------------
resource "aws_eip" "nat" {
  for_each = aws_subnet.public
  domain      = "vpc"
  tags     = { Name = "${var.name}-eip-${each.key}" }
}

resource "aws_nat_gateway" "nat" {
  for_each      = aws_subnet.public
  allocation_id = aws_eip.nat[each.key].id
  subnet_id     = each.value.id
  tags          = { Name = "${var.name}-nat-${each.key}" }

  depends_on = [aws_internet_gateway.igw]
}

# --------------------
# Private Route Tables (one per AZ)
# --------------------
resource "aws_route_table" "private" {
  for_each = aws_nat_gateway.nat

  vpc_id = aws_vpc.this.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = each.value.id
  }

  tags = { Name = "${var.name}-private-rt-${each.key}" }
}

resource "aws_route_table_association" "private_assoc" {
  for_each = aws_subnet.private
  subnet_id = each.value.id

  # map subnet AZ to matching NAT gateway RT
  route_table_id = aws_route_table.private[
    "public-${regex("[0-9]+$", each.key)}"
  ].id
}

# --------------------
# Outputs
# --------------------
output "vpc_id" {
  value = aws_vpc.this.id
}

output "public_subnets" {
  value = values(aws_subnet.public)[*].id
}

output "private_subnets" {
  value = values(aws_subnet.private)[*].id
}

output "igw_id" {
  value = aws_internet_gateway.igw.id
}

output "nat_gateway_ids" {
  value = values(aws_nat_gateway.nat)[*].id
}

output "public_route_table_id" {
  value = aws_route_table.public.id
}

output "private_route_table_ids" {
  value = values(aws_route_table.private)[*].id
}
