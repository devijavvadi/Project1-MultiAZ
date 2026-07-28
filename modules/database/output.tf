# 1. Output the Writer Endpoint (For your application's write/insert queries)
output "cluster_endpoint" {
  description = "The cluster connection endpoint for the primary writer node"
  value       = aws_rds_cluster.production.endpoint
}

# 2. Output the Reader Endpoint (For your application's read/select queries)
output "cluster_reader_endpoint" {
  description = "The cluster connection endpoint for load-balanced read-only queries"
  value       = aws_rds_cluster.production.reader_endpoint
}

# 3. Output the Database Cluster Resource ID
output "cluster_id" {
  description = "The internal AWS resource identifier for the Aurora cluster"
  value       = aws_rds_cluster.production.id
}

# 4. Output the Database Security Group ID
output "database_security_group_id" {
  description = "The ID of the security group protecting the database cluster"
  value       = aws_security_group.db_sg.id
}
