output "vpc_id" {
  description = "VPC ID"
  value       = aws_vpc.this.id
}

output "alb_dns_name" {
  description = "Hit this URL for the app (HTTP) without CloudFront."
  value       = aws_lb.app.dns_name
}

output "alb_url" {
  description = "Convenience HTTP URL for the ALB."
  value       = "http://${aws_lb.app.dns_name}"
}

output "cloudfront_domain" {
  description = "CloudFront domain (HTTPS via default cert). Empty if edge disabled."
  value       = try(aws_cloudfront_distribution.app[0].domain_name, null)
}

output "cloudfront_url" {
  description = "HTTPS URL via CloudFront + WAF."
  value       = try("https://${aws_cloudfront_distribution.app[0].domain_name}", null)
}

output "rds_endpoint" {
  description = "RDS endpoint (private — only reachable from app tier)."
  value       = aws_db_instance.app.address
}

output "db_secret_arn" {
  description = "Secrets Manager ARN for DB credentials."
  value       = aws_secretsmanager_secret.db.arn
}

output "static_bucket" {
  description = "Private S3 bucket for static assets."
  value       = aws_s3_bucket.static.id
}

output "asg_name" {
  description = "Auto Scaling Group name — use for failure-injection demos."
  value       = aws_autoscaling_group.app.name
}

output "dashboard_name" {
  description = "CloudWatch dashboard name."
  value       = aws_cloudwatch_dashboard.app.dashboard_name
}

output "next_steps" {
  description = "What to verify after apply."
  value       = <<-EOT
    1. Open ${try("https://${aws_cloudfront_distribution.app[0].domain_name}", "http://${aws_lb.app.dns_name}")}
    2. Confirm instance id + AZ change when you refresh after terminating one ASG instance.
    3. aws elbv2 describe-target-health --target-group-arn ${aws_lb_target_group.app.arn}
    4. For RDS Multi-AZ demo day: set db_multi_az = true, apply, reboot-with-failover, measure downtime, then set false.
    5. Follow docs/FAILURE-TESTS.md then fill docs/DISASTER-RECOVERY.md with measured RTO.
  EOT
}
