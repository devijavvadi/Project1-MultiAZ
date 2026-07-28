variable "environment" {
  type        = string
  description = "The target deployment environment (e.g., production)"
}

variable "vpc_id" {
  type        = string
  description = "The ID of the custom VPC"
}

variable "private_app_subnet_ids" {
  type        = list(string)
  description = "The list of private application subnet IDs where servers will launch"
}

variable "alb_security_group_id" {
  type        = string
  description = "The security group ID of the ALB to use for firewall chaining"
}

variable "target_group_arn" {
  type        = string
  description = "The Amazon Resource Name of the ALB target group for auto-registration"
}

variable "instance_type" {
  type        = string
  description = "The compute size class for your application servers"
  default     = "t3.micro"
}
