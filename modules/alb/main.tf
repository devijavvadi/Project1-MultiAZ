# 1. Create the Security Group for the Application Load Balancer
resource "aws_security_group" "alb_sg" {
  name        = "${var.environment}-alb-security-group"
  description = "Allows public web traffic inbound to the ALB"
  vpc_id      = var.vpc_id

  # Inbound Rule: Allow standard HTTP web traffic from anywhere
  ingress {
    description = "Allow HTTP from internet"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Outbound Rule: Allow ALB to talk to any resource inside the VPC
  egress {
    description = "Allow ALB to route traffic outward"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "${var.environment}-alb-sg"
    Environment = var.environment
  }
}

# 2. Deploy the Public-Facing Application Load Balancer
resource "aws_lb" "external_alb" {
  name               = "${var.environment}-external-alb"
  internal           = false # Set to false to make it internet-facing
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb_sg.id]
  
  # REFERENCE USED: Spreads the ALB across your public subnets for high availability
  subnets            = var.public_subnet_ids 

  enable_deletion_protection = false # Set to false for easy automated sandbox cleaning

  tags = {
    Name        = "${var.environment}-alb"
    Environment = var.environment
  }
}

# 3. Create the Target Group (Where backend EC2 instances will register themselves)
resource "aws_lb_target_group" "app_tg" {
  name        = "${var.environment}-app-target-group"
  port        = 80
  protocol    = "HTTP"
  vpc_id      = var.vpc_id
  target_type = "instance"

  # Production Best Practice: Active Health Monitoring
  health_check {
    enabled             = true
    path                = "/" # The root path AWS will ping to see if your app is alive
    port                = "traffic-port"
    protocol            = "HTTP"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 3
    unhealthy_threshold = 3
  }

  tags = {
    Name        = "${var.environment}-target-group"
    Environment = var.environment
  }
}

# 4. Create the Routing Listener
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.external_alb.arn
  port              = "80"
  protocol          = "HTTP"

  # Default Action: Forward traffic straight down into your target group
  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.app_tg.arn
  }
}
