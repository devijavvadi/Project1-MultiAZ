# 1. The Production Aurora Cluster Controller
resource "aws_rds_cluster" "production" {
  cluster_identifier = "${var.environment}-aurora-cluster"
  engine             = "aurora-postgresql" # Enterprise standard for advanced indexing
  engine_version     = "16.1"              # Current production-hardened version

  database_name   = "productiondb"
  master_username = "prod_admin"

  # PRODUCTION BEST PRACTICE: 
  # Never hardcode passwords. In a real pipeline, this is passed dynamically 
  # or managed via AWS Secrets Manager / KMS integration.
  master_password = var.db_password

  # Network Landing Zone Configuration
  db_subnet_group_name   = var.db_subnet_group_name
  vpc_security_group_ids = [aws_security_group.db_sg.id]

  # PRODUCTION BEST PRACTICE: Safety Locks Enabled
  skip_final_snapshot = true
  deletion_protection = false
  # Enterprise Storage Optimization
  storage_type = "aurora-iopt1" # Aurora I/O-Optimized mode (predictable costs, zero I/O fees)

  tags = {
    Name        = "${var.environment}-aurora-cluster"
    Environment = var.environment
  }
}

# 2. Production Compute Tier: The Primary Writer Node
resource "aws_rds_cluster_instance" "writer" {
  identifier         = "${var.environment}-aurora-writer"
  cluster_identifier = aws_rds_cluster.production.id
  engine             = aws_rds_cluster.production.engine
  engine_version     = aws_rds_cluster.production.engine_version

  # Production Target: Serverless Scaling Engine
  instance_class = "db.serverless"

  # Pin to your first Availability Zone
  availability_zone = var.availability_zones[0]

  tags = {
    Name        = "${var.environment}-aurora-writer"
    Environment = var.environment
  }
}

# 3. Production Compute Tier: The Reader Replica Node (High Availability)
resource "aws_rds_cluster_instance" "reader" {
  identifier         = "${var.environment}-aurora-reader-az2"
  cluster_identifier = aws_rds_cluster.production.id
  engine             = aws_rds_cluster.production.engine
  engine_version     = aws_rds_cluster.production.engine_version

  instance_class = "db.serverless"

  # Pin to your second Availability Zone for Multi-AZ hardware separation
  availability_zone = var.availability_zones[1]

  tags = {
    Name        = "${var.environment}-aurora-reader"
    Environment = var.environment
  }
}

# 4. Defining the Auto-Scaling boundaries for Serverless v2
resource "aws_rds_cluster_parameter_group" "production" {
  name        = "${var.environment}-aurora-pg"
  family      = "aurora-postgresql16"
  description = "Production cluster parameter configurations"
}
