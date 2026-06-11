#VPC
resource "aws_vpc" "rp" {
  cidr_block           = "10.0.0.0/16"
  instance_tenancy     = "default"
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "rp-vpc"
  }
}

#Internet Gateway
resource "aws_internet_gateway" "rp" {
  vpc_id = aws_vpc.rp.id

  tags = {
    Name = "rp-igw"
  }
}

#Subnet-Public
resource "aws_subnet" "public1" {
  vpc_id                  = aws_vpc.rp.id
  cidr_block              = "10.0.0.0/24"
  availability_zone       = "us-east-1a"
  map_public_ip_on_launch = true

  tags = {
    Name = "rp-subnet-public1"
  }
}

resource "aws_subnet" "public2" {
  vpc_id                  = aws_vpc.rp.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "us-east-1b"
  map_public_ip_on_launch = true

  tags = {
    Name = "rp-subnet-public2"
  }
}

#Subnet-Private
resource "aws_subnet" "private1" {
  vpc_id            = aws_vpc.rp.id
  cidr_block        = "10.0.128.0/24"
  availability_zone = "us-east-1a"

  tags = {
    Name = "rp-subnet-private1"
  }
}

resource "aws_subnet" "private2" {
  vpc_id            = aws_vpc.rp.id
  cidr_block        = "10.0.129.0/24"
  availability_zone = "us-east-1b"

  tags = {
    Name = "rp-subnet-private2"
  }
}

#Elastic-IP
resource "aws_eip" "nat" {
  domain = "vpc"

  tags = {
    Name = "rp-eip-nat"
  }
}

#Nat-Gateway
resource "aws_nat_gateway" "rp" {
  allocation_id = aws_eip.nat.id
  subnet_id     = aws_subnet.public1.id

  tags = {
    Name = "rp-nat-public1"
  }

  depends_on = [aws_internet_gateway.rp]
}

#Route_Table_Public
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.rp.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.rp.id
  }

  tags = {
    Name = "rp-rtb-public"
  }
}

resource "aws_route_table_association" "public1" {
  subnet_id      = aws_subnet.public1.id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "public2" {
  subnet_id      = aws_subnet.public2.id
  route_table_id = aws_route_table.public.id
}

#Route_Table_Private
resource "aws_route_table" "private" {
  vpc_id = aws_vpc.rp.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.rp.id
  }

  tags = {
    Name = "rp-rtb-private"
  }
}

#Route_Table_Association
resource "aws_route_table_association" "private1" {
  subnet_id      = aws_subnet.private1.id
  route_table_id = aws_route_table.private.id
}

resource "aws_route_table_association" "private2" {
  subnet_id      = aws_subnet.private2.id
  route_table_id = aws_route_table.private.id
}