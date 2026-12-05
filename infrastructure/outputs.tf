
# Project: Secure Multi-VPC Architecture
# Purpose: Display infrastructure information

# VPC IDs
output "vpc_a_id" {
  description = "ID of VPC A"
  value       = aws_vpc.vpc_a.id
}

output "vpc_b_id" {
  description = "ID of VPC B"
  value       = aws_vpc.vpc_b.id
}

# Subnet IDs
output "public_subnet_a_id" {
  description = "Public subnet ID in VPC A"
  value       = aws_subnet.public_a.id
}

output "private_subnet_a_id" {
  description = "Private subnet ID in VPC A"
  value       = aws_subnet.private_a.id
}

output "private_subnet_b_id" {
  description = "Private subnet ID in VPC B"
  value       = aws_subnet.private_b.id
}

# VPC Peering Connection
output "vpc_peering_id" {
  description = "VPC Peering connection ID"
  value       = aws_vpc_peering_connection.peer.id
}

# Bastion Host
output "bastion_public_ip" {
  description = "Public IP address of Bastion Host"
  value       = aws_instance.bastion.public_ip
}

output "bastion_private_ip" {
  description = "Private IP address of Bastion Host"
  value       = aws_instance.bastion.private_ip
}

# App-A
output "app_a_instance_id" {
  description = "EC2 instance ID of App-A"
  value       = aws_instance.app_a.id
}

output "app_a_private_ip" {
  description = "Private IP address of App-A"
  value       = aws_instance.app_a.private_ip
}

# App-B
output "app_b_instance_id" {
  description = "EC2 instance ID of App-B"
  value       = aws_instance.app_b.id
}

output "app_b_private_ip" {
  description = "Private IP address of App-B"
  value       = aws_instance.app_b.private_ip
}

# Connectivity Testing Command
output "connectivity_test_command" {
  description = "Run this command from App-A"
  value       = "ping -c 4 ${aws_instance.app_b.private_ip}"
}
