resource "aws_vpc" "main"{
  # 1. REQUIRED: The network size and range
  cidr_block =  var.vpc_cidr

  # 2. RECOMMENDED: Enables internal AWS domain names for your instances
  enable_dns_hostnames = true

  # 3. RECOMMENDED: Enables the internal AWS DNS resolution service
  enable_dns_support = true

  # 4. RECOMMENDED: Ensures dedicated tenancy isn't accidentally forced (saves cost)
  instance_tenancy = "default"

  # 5. BEST PRACTICE: Resource labeling for tracking
   tags = {
    Name        = "${var.environment}-vpc" 
    Environment = var.environment
  }
}

resource "aws_subnet" "public" {

    count = length(var.public_subnet_cidrs)

    vpc               = aws_vpc.main.id
    cidr_block        = var.public_subnet_cidrs[count.index]
    availability_zones= var.availability_zones[count.index]

    map_public_ip_on_launch = true # Best practice for public subnets

    tags = {
      Name        = "${var.environment}-public-subnet-${count.index + 1}"
      Environment = var.environment
  }
}


resource "aws_subnet" "private_app" {
    
    count = length(var.private_app_subnet_cidrs)

    vpc               = aws_vpc.main.id
    cidr_block        = var.private_app_subnet_cidrs[count.index]
    availability_zones= var.availability_zones[count.index]

    tags = {
      Name        = "${var.environment}-private_app-${count.index + 1}"
      Environment = var.environment
  }
}


