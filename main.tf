# ==============================================================================
# PHASE 1: CORE VPC NETWORK TOPOLOGY (The Base Highway Layer)
# ==============================================================================
module "vpc" {
  source = "./modules/vpc"

  environment              = var.environment
  vpc_cidr                 = var.vpc_cidr
  public_subnet_cidrs      = var.public_subnet_cidrs
  private_app_subnet_cidrs = var.private_app_subnet_cidrs
  private_db_subnet_cidrs  = var.private_db_subnet_cidrs
  availability_zones       = var.availability_zones
}

# ==============================================================================
# PHASE 2: PUBLIC EDGE INFRASTRUCTURE (The Traffic Entry Gateway)
# ==============================================================================
module "alb" {
  source = "./modules/alb"

  environment = var.environment

  # CATCHES network anchors exported from the VPC module
  vpc_id            = module.vpc.vpc_id
  public_subnet_ids = module.vpc.public_subnet_ids
}

# ==============================================================================
# PHASE 3: PRIVATE APPLICATION COMPUTE CLUSTER (The Auto-Scaling Core Tier)
# ==============================================================================
module "compute" {
  source = "./modules/compute"

  environment = var.environment

  # CATCHES network tracking IDs from the VPC module
  vpc_id                 = module.vpc.vpc_id
  private_app_subnet_ids = module.vpc.private_app_subnet_ids

  # CATCHES traffic and routing constraints from the ALB module
  target_group_arn      = module.alb.target_group_arn
  alb_security_group_id = module.alb.alb_security_group_id
}

# ==============================================================================
# PHASE 4: HIGH-AVAILABILITY PRODUCTION STORAGE DISKS (The Serverless DB Tier)
# ==============================================================================
module "database" {
  source = "./modules/database"

  environment        = var.environment
  vpc_cidr           = var.vpc_cidr
  availability_zones = var.availability_zones
  db_password        = var.db_password

  # CATCHES network parameters directly from the VPC module outputs
  vpc_id               = module.vpc.vpc_id
  db_subnet_group_name = module.vpc.db_subnet_group_name
}
