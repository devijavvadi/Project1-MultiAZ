# 1. Look up the latest official Amazon Linux 2023 AMI dynamically
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }
}

# 2. Create the Security Group for the Application Servers
resource "aws_security_group" "ec2_sg" {
  name        = "${var.environment}-ec2-security-group"
  description = "Isolates application compute nodes inside the private tier"
  vpc_id      = var.vpc_id

  # Inbound Rule: Strict Firewall Chaining
  # This blocks the open internet and ONLY allows traffic originating from your ALB
  ingress {
    description     = "Allow inbound HTTP traffic strictly from the ALB"
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [var.alb_security_group_id] # Chains directly to your ALB firewall
  }

  # Outbound Rule: Allows servers to talk to the NAT Gateways for downloads/patches
  egress {
    description = "Allow all outbound traffic via the network routing layer"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "${var.environment}-ec2-sg"
    Environment = var.environment
  }
}

# 3. Create the Launch Template (The blueprint blueprint for stamping out instances)
resource "aws_launch_template" "app" {
  name_prefix   = "${var.environment}-app-template-"
  image_id      = data.aws_ami.amazon_linux.id
  instance_type = var.instance_type

  # Attach the private security group guard we just created above
  network_interfaces {
    associate_public_ip_address = false # Forces instances to stay hidden with private IPs only
    security_groups             = [aws_security_group.ec2_sg.id]
  }

  # Startup Script (User Data): Boots up a standard web server automatically on startup
  user_data = base64encode(<<-EOF
              #!/bin/bash
              dnf update -y
              dnf install -y httpd
              systemctl start httpd
              systemctl enable httpd
              echo "<h1>Hello World from production app server deployed via Terraform</h1>" > /var/www/html/index.html
              EOF
  )

  lifecycle {
    create_before_destroy = true
  }

  tags = {
    Name        = "${var.environment}-launch-template"
    Environment = var.environment
  }
}

# 4. Create the Self-Healing Auto Scaling Group (ASG)
resource "aws_autoscaling_group" "app_asg" {
  name_prefix         = "${var.environment}-asg-"
  vpc_zone_identifier = var.private_app_subnet_ids # Spreads instances across Private App Subnets A & B

  # Define the operational footprint boundaries
  desired_capacity = 2 # Always maintain exactly 2 running servers for high availability
  min_size         = 2 # Floor boundary limit
  max_size         = 5 # Ceiling boundary limit for traffic spikes

  # Link the group to your instance blueprint
  launch_template {
    id      = aws_launch_template.app.id
    version = "$Latest"
  }

  # Link the instances directly to your ALB Target Group
  target_group_arns = [var.target_group_arn]

  # Configuration settings to let the ALB determine if a server is dead or broken
  health_check_type         = "ELB"
  health_check_grace_period = 300

  # Instructs AWS to update names gracefully during dynamic scale events
  tag {
    key                 = "Name"
    value               = "${var.environment}-app-instance"
    propagate_at_launch = true
  }

  lifecycle {
    create_before_destroy = true
  }
}
