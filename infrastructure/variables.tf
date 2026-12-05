
# Project: Secure Multi-VPC Architecture
# Purpose: Define Terraform input variables

# AWS Region
variable "aws_region" {
  description = "AWS region for infrastructure deployment"
  type        = string
  default     = "us-east-1"
}

# Availability Zone
variable "availability_zone" {
  description = "Availability Zone for the subnets"
  type        = string
  default     = "us-east-1a"
}

# EC2 Instance Type
variable "instance_type" {
  description = "Instance type for all three EC2 instances"
  type        = string
  default     = "t3.micro"
}

# EC2 Key Pair
variable "key_name" {
  description = "Name of an existing AWS EC2 key pair"
  type        = string
}

# Trusted SSH IP Address
variable "allowed_ssh_cidr" {
  description = "Trusted public IPv4 address in CIDR notation"
  type        = string

  validation {
    condition = (
      can(cidrnetmask(var.allowed_ssh_cidr)) &&
      endswith(var.allowed_ssh_cidr, "/32")
    )

    error_message = "Provide a valid IPv4 CIDR with a /32 prefix."
  }
}
