
# Secure Multi-VPC Architecture Using AWS VPC Peering and Bastion Host

![AWS](https://img.shields.io/badge/AWS-Cloud-FF9900)
![Linux](https://img.shields.io/badge/Linux-Amazon_Linux_2023-blue)
![Networking](https://img.shields.io/badge/Domain-Cloud_Networking-green)
![Security](https://img.shields.io/badge/Security-IAM-red)

## Project Overview

This project demonstrates the design and implementation of a secure multi-VPC network architecture on Amazon Web Services (AWS).

The infrastructure consists of two Virtual Private Clouds connected through VPC Peering, enabling private communication between EC2 instances across isolated networks.

A Bastion Host provides controlled administrative access to private EC2 instances without exposing them directly to the public internet.

The project also demonstrates practical network troubleshooting, IAM-based authentication, routing, and cloud security.

## Project Objectives

- Design an isolated multi-VPC cloud infrastructure.
- Configure public and private subnets.
- Establish private communication using VPC Peering.
- Implement a Bastion Host for secure administrative access.
- Configure route tables and security groups.
- Implement least-privilege IAM permissions.
- Troubleshoot SSH and network connectivity issues.
- Validate private-to-private communication.

## Architecture Diagram

![AWS Architecture](architecture/AWS-VPC-Peering-Architecture.png)

## AWS Services Used

| AWS Service | Purpose |
|---|---|
| Amazon VPC | Network isolation |
| Amazon EC2 | Virtual server deployment |
| VPC Peering | Private communication between VPCs |
| Internet Gateway | Internet connectivity for the public subnet |
| Route Tables | Network traffic routing |
| Security Groups | Instance-level traffic control |
| Network ACLs | Subnet-level traffic control |
| AWS IAM | Access and permission management |
| EC2 Instance Connect | Temporary SSH authentication |

## Technologies and Tools

- Amazon Web Services (AWS)
- Amazon Linux 2023
- AWS CLI
- Linux Terminal
- Windows PowerShell
- SSH
- TCP/IP
- ICMP
- GitHub

## Infrastructure Configuration

### Region

US East (N. Virginia) - us-east-1

### VPC Configuration

| Resource | CIDR Block |
|---|---|
| VPC A | 10.10.0.0/16 |
| VPC B | 10.20.0.0/16 |

### Subnet Configuration

| Subnet | CIDR Block | Type |
|---|---|---|
| VPC A Public Subnet | 10.10.1.0/24 | Public |
| VPC A Private Subnet | 10.10.2.0/24 | Private |
| VPC B Private Subnet | 10.20.1.0/24 | Private |

### EC2 Instances

| Instance | Private IP | Purpose |
|---|---|---|
| ewb-bastion | 10.10.1.10 | Administrative access |
| ewb-app-a | 10.10.2.10 | Private application server |
| ewb-app-b | 10.20.1.26 | Private application server |

All three instances use Amazon Linux 2023.

## Implementation Process

### Step 1: Create Virtual Private Clouds

Created two VPCs with non-overlapping CIDR blocks to establish isolated network environments.

### Step 2: Configure Subnets

Created one public subnet and one private subnet in VPC A, along with a private subnet in VPC B.

### Step 3: Configure Internet Gateway

Created and attached an Internet Gateway to VPC A to provide internet connectivity for the Bastion Host.

### Step 4: Launch EC2 Instances

Deployed three EC2 instances:

- Bastion Host in the public subnet of VPC A.
- App-A in the private subnet of VPC A.
- App-B in the private subnet of VPC B.

### Step 5: Establish VPC Peering

Created and accepted a VPC Peering connection between VPC A and VPC B.

### Step 6: Configure Route Tables

| Route Table | Destination | Target |
|---|---|---|
| VPC A Public | 0.0.0.0/0 | Internet Gateway |
| VPC A Public | 10.20.0.0/16 | VPC Peering |
| VPC A Private | 10.20.0.0/16 | VPC Peering |
| VPC B Private | 10.10.0.0/16 | VPC Peering |

These routes enable private communication between the two VPCs.

### Step 7: Configure Security Groups

Configured security groups to control SSH and ICMP traffic.

- Restricted public SSH access to the Bastion Host.
- Allowed private SSH access from Bastion to App-A.
- Allowed required ICMP traffic for connectivity testing.
- Avoided direct public exposure of private instances.

### Step 8: Configure IAM-Based SSH Authentication

Created a custom IAM policy granting the following permission:

`ec2-instance-connect:SendSSHPublicKey`

The policy restricted access to App-A and the ec2-user operating system account.

Created an IAM role and attached it to the Bastion Host to obtain temporary AWS credentials.

Generated a temporary SSH key pair and used EC2 Instance Connect to authenticate with App-A.

This approach avoided transferring the original private PEM key to the Bastion Host.

### Step 9: Validate VPC Peering Connectivity

Connected to App-A through the Bastion Host and performed an ICMP connectivity test against App-B.

Command:

    ping -c 4 10.20.1.26

Success criteria:

- Four packets transmitted.
- Four packets received.
- Zero percent packet loss.

The connectivity test verifies private communication between EC2 instances located in different VPCs.

## Challenges and Troubleshooting

### Challenge 1: SSH Configuration Error

Problem:

The SSH client failed to recognize the configured Bastion alias due to an invalid keyword in the SSH configuration file.

Solution:

Corrected the configuration file and verified hostname resolution using:

    ssh -G ewb-bastion

### Challenge 2: Port 22 Connectivity Failure

Problem:

Direct SSH connectivity from Windows PowerShell to the Bastion Host failed.

Troubleshooting performed:

- Verified EC2 instance status.
- Checked the public IPv4 address.
- Verified security group inbound rules.
- Checked the SSH service.
- Verified that port 22 was listening.
- Tested TCP connectivity using PowerShell.

Commands used:

    Test-NetConnection 3.239.181.24 -Port 22

    sudo systemctl status sshd

    sudo ss -lntp | grep ':22'

Alternative solution:

Used browser-based EC2 Instance Connect and IAM-based temporary SSH authentication.

The exact cause of the direct laptop SSH connectivity failure was not conclusively identified.

### Challenge 3: Missing AWS Credentials

Problem:

AWS CLI returned an Unable to locate credentials error.

Solution:

Created a least-privilege IAM policy and attached an IAM role to the Bastion Host, enabling temporary AWS credentials without storing permanent access keys.

### Challenge 4: Private Instance SSH Authentication

Problem:

SSH authentication to App-A failed because the required private key was unavailable on the Bastion Host.

Solution:

Generated a temporary SSH key pair and used EC2 Instance Connect to send the public key to App-A.

## Security Best Practices

- Used private subnets for application instances.
- Restricted public SSH access.
- Implemented least-privilege IAM permissions.
- Used temporary AWS credentials.
- Avoided copying the original private PEM key to Bastion.
- Removed temporary SSH keys after testing.
- Detached and deleted temporary IAM resources.

## Project Screenshots

Implementation screenshots are available in the [screenshots directory](screenshots/).

The screenshots demonstrate:

- VPC and subnet creation.
- Internet Gateway configuration.
- EC2 instance deployment.
- Active VPC Peering connection.
- Route table configuration.
- Security group configuration.
- IAM policy and role configuration.
- Bastion and App-A SSH connectivity.
- Private-to-private connectivity testing.

## Skills Demonstrated

- AWS Cloud Networking
- VPC Architecture Design
- Network Segmentation
- VPC Peering
- Linux System Administration
- SSH Troubleshooting
- TCP/IP Networking
- IAM and Access Management
- Cloud Security
- Network Connectivity Testing
- Technical Documentation

## Future Enhancements

- Automate infrastructure deployment using Terraform.
- Implement VPC Flow Logs for network monitoring.
- Configure Amazon CloudWatch monitoring.
- Explore AWS Systems Manager Session Manager.
- Implement a multi-Availability Zone architecture.
- Automate connectivity testing using Bash scripts.

## Resource Cleanup

Temporary SSH keys, IAM policies, and IAM roles were removed after connectivity testing.

EC2 instances and other AWS resources should be terminated or deleted when no longer required to avoid unnecessary charges.

## Conclusion

This project demonstrates the implementation of a secure multi-VPC architecture using AWS networking and security services.

It provides hands-on experience in cloud infrastructure deployment, private networking, secure administrative access, IAM-based authentication, and real-world troubleshooting.

## Author

Information Technology Student | Aspiring Cloud and DevOps Engineer
