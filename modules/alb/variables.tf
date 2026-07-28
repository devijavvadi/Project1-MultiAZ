variable "environment" {
  type        = string
  description = "The target deployment environment (e.g., production)"
}

variable "vpc_id" {
  type        = string
  description = "The ID of the custom VPC"
}

variable "public_subnet_ids" {
  type        = list(string)
  description = "The list of public subnet IDs where the ALB will be deployed"
}
