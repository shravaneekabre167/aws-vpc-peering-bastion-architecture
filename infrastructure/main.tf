
# Project: Secure Multi-VPC Architecture
# Infrastructure as Code using Terraform

terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

# ==============================
# VPC A
# ==============================

resource "aws_vpc" "vpc_a" {
  cidr_block           = "10.10.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "ewb-vpc-a"
  }
}

# ==============================
# VPC B
# ==============================

resource "aws_vpc" "vpc_b" {
  cidr_block           = "10.20.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "ewb-vpc-b"
  }
}

# ==============================
# Public Subnet - VPC A
# ==============================

resource "aws_subnet" "public_a" {
  vpc_id                  = aws_vpc.vpc_a.id
  cidr_block              = "10.10.1.0/24"
  availability_zone       = var.availability_zone
  map_public_ip_on_launch = true

  tags = {
    Name = "ewb-public-subnet-a"
  }
}

# ==============================
# Private Subnet - VPC A
# ==============================

resource "aws_subnet" "private_a" {
  vpc_id            = aws_vpc.vpc_a.id
  cidr_block        = "10.10.2.0/24"
  availability_zone = var.availability_zone

  tags = {
    Name = "ewb-private-subnet-a"
  }
}

# ==============================
# Private Subnet - VPC B
# ==============================

resource "aws_subnet" "private_b" {
  vpc_id            = aws_vpc.vpc_b.id
  cidr_block        = "10.20.1.0/24"
  availability_zone = var.availability_zone

  tags = {
    Name = "ewb-private-subnet-b"
  }
}

# ==============================
# Internet Gateway
# ==============================

resource "aws_internet_gateway" "igw_a" {
  vpc_id = aws_vpc.vpc_a.id

  tags = {
    Name = "ewb-igw-a"
  }
}

# ==============================
# VPC Peering Connection
# ==============================

resource "aws_vpc_peering_connection" "peer" {
  vpc_id      = aws_vpc.vpc_a.id
  peer_vpc_id = aws_vpc.vpc_b.id
  auto_accept = true

  tags = {
    Name = "ewb-vpc-peering"
  }
}

# ==============================
# Public Route Table - VPC A
# ==============================

resource "aws_route_table" "public_a" {
  vpc_id = aws_vpc.vpc_a.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw_a.id
  }

  route {
    cidr_block                = "10.20.0.0/16"
    vpc_peering_connection_id = aws_vpc_peering_connection.peer.id
  }

  tags = {
    Name = "ewb-public-rt-a"
  }
}

# ==============================
# Private Route Table - VPC A
# ==============================

resource "aws_route_table" "private_a" {
  vpc_id = aws_vpc.vpc_a.id

  route {
    cidr_block                = "10.20.0.0/16"
    vpc_peering_connection_id = aws_vpc_peering_connection.peer.id
  }

  tags = {
    Name = "ewb-private-rt-a"
  }
}

# ==============================
# Private Route Table - VPC B
# ==============================

resource "aws_route_table" "private_b" {
  vpc_id = aws_vpc.vpc_b.id

  route {
    cidr_block                = "10.10.0.0/16"
    vpc_peering_connection_id = aws_vpc_peering_connection.peer.id
  }

  tags = {
    Name = "ewb-private-rt-b"
  }
}

# ==============================
# Route Table Associations
# ==============================

resource "aws_route_table_association" "public_a" {
  subnet_id      = aws_subnet.public_a.id
  route_table_id = aws_route_table.public_a.id
}

resource "aws_route_table_association" "private_a" {
  subnet_id      = aws_subnet.private_a.id
  route_table_id = aws_route_table.private_a.id
}

resource "aws_route_table_association" "private_b" {
  subnet_id      = aws_subnet.private_b.id
  route_table_id = aws_route_table.private_b.id
}



# ==============================
# Bastion Security Group
# ==============================

resource "aws_security_group" "bastion_sg" {
  name        = "ewb-bastion-sg"
  description = "Allow restricted SSH access to Bastion"
  vpc_id      = aws_vpc.vpc_a.id

  ingress {
    description = "SSH from trusted IP"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.allowed_ssh_cidr]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "ewb-bastion-sg"
  }
}

# ==============================
# App-A Security Group
# ==============================

resource "aws_security_group" "app_a_sg" {
  name        = "ewb-app-a-sg"
  description = "Allow SSH from Bastion"
  vpc_id      = aws_vpc.vpc_a.id

  ingress {
    description     = "SSH from Bastion"
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.bastion_sg.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "ewb-app-a-sg"
  }
}

# ==============================
# App-B Security Group
# ==============================

resource "aws_security_group" "app_b_sg" {
  name        = "ewb-app-b-sg"
  description = "Allow SSH and cross-VPC ICMP"
  vpc_id      = aws_vpc.vpc_b.id

  ingress {
    description = "SSH from Bastion"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["10.10.1.10/32"]
  }

  ingress {
    description = "ICMP echo request from App-A"
    from_port   = 8
    to_port     = 0
    protocol    = "icmp"
    cidr_blocks = ["10.10.2.10/32"]
  }

  ingress {
    description = "ICMP echo request from Bastion"
    from_port   = 8
    to_port     = 0
    protocol    = "icmp"
    cidr_blocks = ["10.10.1.10/32"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "ewb-app-b-sg"
  }
}

# ==============================
# Amazon Linux 2023 AMI
# ==============================

data "aws_ssm_parameter" "amazon_linux" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

# ==============================
# Bastion Host
# ==============================

resource "aws_instance" "bastion" {
  ami                         = data.aws_ssm_parameter.amazon_linux.value
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.public_a.id
  key_name                    = var.key_name
  private_ip                  = "10.10.1.10"
  associate_public_ip_address = true

  vpc_security_group_ids = [
    aws_security_group.bastion_sg.id
  ]

  metadata_options {
    http_tokens = "required"
  }

  root_block_device {
    encrypted = true
  }

  tags = {
    Name = "ewb-bastion"
  }
}

# ==============================
# App-A Private EC2 Instance
# ==============================

resource "aws_instance" "app_a" {
  ami                         = data.aws_ssm_parameter.amazon_linux.value
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.private_a.id
  key_name                    = var.key_name
  private_ip                  = "10.10.2.10"
  associate_public_ip_address = false

  vpc_security_group_ids = [
    aws_security_group.app_a_sg.id
  ]

  metadata_options {
    http_tokens = "required"
  }

  root_block_device {
    encrypted = true
  }

  tags = {
    Name = "ewb-app-a"
  }
}

# ==============================
# App-B Private EC2 Instance
# ==============================

resource "aws_instance" "app_b" {
  ami                         = data.aws_ssm_parameter.amazon_linux.value
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.private_b.id
  key_name                    = var.key_name
  private_ip                  = "10.20.1.26"
  associate_public_ip_address = false

  vpc_security_group_ids = [
    aws_security_group.app_b_sg.id
  ]

  metadata_options {
    http_tokens = "required"
  }

  root_block_device {
    encrypted = true
  }

  tags = {
    Name = "ewb-app-b"
  }
}
