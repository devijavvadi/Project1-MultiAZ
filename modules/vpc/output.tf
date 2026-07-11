# 1. Output the VPC ID (Required by almost every other AWS resource)
output "vpc_id" {
  description = "The ID of the created production VPC"
  value       = aws_vpc.main.id
}

# 2. Output the Master VPC CIDR Block (Useful for setting up Security Group rules)
output "    " {
  description = "The primary CIDR block allocated to the VPC"
  value       = aws_vpc.main.cidr_block
}

# 3. Output the Route Table ID (Useful if you need to add custom routes later)
output "public_route_table_id" {
  description = "The ID of the main public routing table"
  value       = aws_route_table.public_rt.id
}