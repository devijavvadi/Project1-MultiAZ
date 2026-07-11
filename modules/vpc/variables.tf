# 1. Master VPC CIDR Block
variable "vpc_cidr" {
  type        = string
  description = "The primary IP address range (CIDR block) for the VPC network"
  default     = "10.0.0.0/16"
}

# 2. Environment Tag Configuration
variable "environment" {
  type        = string
  description = "The deployment environment name used for resource tagging and isolation"
  default     = "production"
}

# 3. Public Subnet CIDR Allocations
variable "public_subnet_cidrs" {
  type        = list(string)
  description = "List of public subnet CIDR blocks, exactly one per targeted Availability Zone"
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

# 4. Private Application Subnet CIDR Allocations
variable "private_app_subnet_cidrs" {
  type        = list(string)
  description = "List of private subnet CIDR blocks for EC2 Auto Scaling web application nodes"
  default     = ["10.0.11.0/24", "10.0.12.0/24"]
}

# 5. Private Database Subnet CIDR Allocations
variable "private_db_subnet_cidrs" {
  type        = list(string)
  description = "List of strictly isolated private subnet CIDR blocks for Aurora and Redis"
  default     = ["10.0.21.0/24", "10.0.22.0/24"]
}

# 6. Target Availability Zones
variable "availability_zones" {
  type        = list(string)
  description = "The explicit names or identifiers of the AWS Availability Zones to deploy into"
  default     = ["us-east-1a", "us-east-1b"]
}
