output "vpc_id" {
  description = "The ID of the created production VPC"
  value       = aws_vpc.main.id
}

output "vpc_cidr_block" {
  description = "The primary CIDR block allocated to the VPC"
  value       = aws_vpc.main.cidr_block
}

output "public_route_table_id" {
  description = "The ID of the main public routing table"
  value       = aws_route_table.public_rt.id
}

output "public_subnet_ids" {
  description = "List of IDs of the created public subnets"
  value       = aws_subnet.public[*].id
}

output "private_app_subnet_ids" {
  description = "List of IDs of the private application subnets"
  value       = aws_subnet.private_app[*].id
}

output "nat_gateway_public_ips" {
  description = "The static public Elastic IP addresses assigned to the NAT Gateways"
  value       = aws_eip.nat[*].public_ip
}

output "nat_gateway_ids" {
  description = "The resource IDs of the deployed NAT Gateways"
  value       = aws_nat_gateway.nat[*].id
}

output "private_route_table_ids" {
  description = "The resource IDs of the private routing tables"
  value       = aws_route_table.private_rt[*].id
}

output "database_subnet_ids" {
  description = "List of IDs of the isolated database subnets"
  value       = aws_subnet.database[*].id
}

output "db_subnet_group_name" {
  description = "The name of the DB subnet group created for the Aurora cluster"
  value       = aws_db_subnet_group.aurora.name
}
