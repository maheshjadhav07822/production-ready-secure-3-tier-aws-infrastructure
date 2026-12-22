# Create the main VPC for the 3-tier architecture
resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name        = "${var.project_name}-vpc"
    Environment = "dev"
  }
}


# Create public subnets for internet-facing resources like ALB and NAT Gateway
resource "aws_subnet" "public" {
  count = length(var.public_subnet_cidrs)

  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.public_subnet_cidrs[count.index]
  availability_zone       = var.availability_zones[count.index]
  map_public_ip_on_launch = true

  tags = {
    Name        = "${var.project_name}-public-${count.index + 1}"
    Environment = "dev"
    Tier        = "public"
  }
}

# Create private application subnets for EC2 instances
resource "aws_subnet" "private_app" {
  count = length(var.private_app_subnet_cidrs)

  vpc_id            = aws_vpc.main.id
  cidr_block        = var.private_app_subnet_cidrs[count.index]
  availability_zone = var.availability_zones[count.index]

  tags = {
    Name        = "${var.project_name}-private-app-${count.index + 1}"
    Environment = "dev"
    Tier        = "private-app"
  }
}

# Create private database subnets for RDS
resource "aws_subnet" "private_db" {
  count = length(var.private_db_subnet_cidrs)

  vpc_id            = aws_vpc.main.id
  cidr_block        = var.private_db_subnet_cidrs[count.index]
  availability_zone = var.availability_zones[count.index]

  tags = {
    Name        = "${var.project_name}-private-db-${count.index + 1}"
    Environment = "dev"
    Tier        = "private-db"
  }
}


# Create an Internet Gateway to provide internet connectivity to the VPC
resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = {

    Name        = "${var.project_name}-igw"
    Environment = "dev"
  }
}


# Create a public route table for internet-facing resources
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  # Route all internet-bound traffic through the Internet Gateway
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }

  tags = {
    Name        = "${var.project_name}-public-rt"
    Environment = "dev"
  }
}

# Associate the public route table with both public subnets
resource "aws_route_table_association" "public" {
  count = length(aws_subnet.public)

  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public.id
}


# Allocate a static public IP address for the NAT Gateway
resource "aws_eip" "nat" {
  domain = "vpc"

  tags = {
    Name        = "${var.project_name}-nat-eip"
    Environment = "dev"
  }
}

# Create a NAT Gateway in the first public subnet
resource "aws_nat_gateway" "main" {
  allocation_id = aws_eip.nat.id
  subnet_id     = aws_subnet.public[0].id

  # Ensure the Internet Gateway is attached before creating NAT Gateway
  depends_on = [aws_internet_gateway.main]

  tags = {
    Name        = "${var.project_name}-nat"
    Environment = "dev"
  }
}

# Create private route tables for application subnets
resource "aws_route_table" "private_app" {
  count = length(var.private_app_subnet_cidrs)

  vpc_id = aws_vpc.main.id

  # Send outbound internet traffic through the shared NAT Gateway
  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.main.id
  }

  tags = {
    Name        = "${var.project_name}-private-app-rt-${count.index + 1}"
    Environment = "dev"
    Tier        = "private-app"
  }
}

# Associate each private application subnet with its route table
resource "aws_route_table_association" "private_app" {
  count = length(aws_subnet.private_app)

  subnet_id      = aws_subnet.private_app[count.index].id
  route_table_id = aws_route_table.private_app[count.index].id
}


# Create a private route table for database subnets
resource "aws_route_table" "private_db" {
  vpc_id = aws_vpc.main.id

  # AWS automatically provides a local route for communication within the VPC

  tags = {
    Name        = "${var.project_name}-private-db-rt"
    Environment = "dev"
    Tier        = "private-db"
  }
}

# Associate the database route table with both private DB subnets
resource "aws_route_table_association" "private_db" {
  count = length(aws_subnet.private_db)

  subnet_id      = aws_subnet.private_db[count.index].id
  route_table_id = aws_route_table.private_db.id
}

# Create an S3 Gateway VPC Endpoint for private S3 access
resource "aws_vpc_endpoint" "s3" {
  vpc_id            = aws_vpc.main.id
  service_name      = "com.amazonaws.ap-south-1.s3"
  vpc_endpoint_type = "Gateway"

  # Associate the endpoint with both private application route tables
  route_table_ids = aws_route_table.private_app[*].id

  tags = {
    Name        = "${var.project_name}-s3-endpoint"
    Environment = "dev"
  }
}