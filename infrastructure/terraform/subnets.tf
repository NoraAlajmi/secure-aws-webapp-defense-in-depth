# Public subnets — one per AZ, required for the Application Load Balancer.
# map_public_ip_on_launch is off: only the ALB sits here, and it gets its
# own public IPs independent of subnet auto-assignment. No other ENI should
# be launched directly into these subnets.
resource "aws_subnet" "public" {
  count = length(var.availability_zones)

  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.public_subnet_cidrs[count.index]
  availability_zone       = var.availability_zones[count.index]
  map_public_ip_on_launch = false

  tags = {
    Name = "${var.project_name}-public-${var.availability_zones[count.index]}"
    Tier = "public"
  }
}

# Single private subnet — hosts the Fargate task. Pinned to one AZ; no HA
# requirement for a desired_count = 1 lab task. Reaches AWS services only
# through VPC endpoints (see vpc_endpoints.tf) — no NAT Gateway, no route
# to the general internet.
resource "aws_subnet" "private" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.private_subnet_cidr
  availability_zone       = var.availability_zones[0]
  map_public_ip_on_launch = false

  tags = {
    Name = "${var.project_name}-private-${var.availability_zones[0]}"
    Tier = "private"
  }
}
