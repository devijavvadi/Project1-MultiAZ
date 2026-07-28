output "asg_name" {
  description = "The resource execution identifier of the Auto Scaling Group"
  value       = aws_autoscaling_group.app_asg.name
}

output "ec2_security_group_id" {
  description = "The firewall security group ID protecting your application nodes"
  value       = aws_security_group.ec2_sg.id
}
