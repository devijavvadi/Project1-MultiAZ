output "alb_dns_name" {
  description = "The public URL endpoint of the Application Load Balancer"
  value       = aws_lb.external_alb.dns_name
}

output "target_group_arn" {
  description = "The Amazon Resource Name of the target group for EC2 attachments"
  value       = aws_lb_target_group.app_tg.arn
}

output "alb_security_group_id" {
  description = "The security group ID of the ALB to use for EC2 firewall chaining"
  value       = aws_security_group.alb_sg.id
}
