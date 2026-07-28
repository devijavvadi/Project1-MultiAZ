output "application_load_balancer_url" {
  description = "The public URL web address to reach your application"
  value       = module.alb.alb_dns_name
}

output "aurora_writer_endpoint" {
  description = "The master database cluster endpoint string for application configurations"
  value       = module.database.cluster_endpoint
}

output "aurora_reader_endpoint" {
  description = "The load-balanced database replica read-only endpoint string"
  value       = module.database.cluster_reader_endpoint
}

output "nat_gateway_static_ips" {
  description = "The public static IPs assigned to your NAT Gateways for external firewall whitelisting"
  value       = module.vpc.nat_gateway_public_ips
}
