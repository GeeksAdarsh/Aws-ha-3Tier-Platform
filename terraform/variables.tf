variable "region" {
  description = "AWS region for the platform (Mumbai for this portfolio)."
  type        = string
  default     = "ap-south-1"
}

variable "name_prefix" {
  description = "Prefix for resource names."
  type        = string
  default     = "ha3tier"
}

variable "environment" {
  description = "Environment tag (lab / staging / prod)."
  type        = string
  default     = "lab"
}

variable "owner" {
  description = "Owner tag — your name or email."
  type        = string
}

variable "vpc_cidr" {
  description = "VPC CIDR."
  type        = string
  default     = "10.0.0.0/16"
}

variable "ssh_allowed_cidrs" {
  description = "Unused — app tier has no SSH. Kept so you can document the choice."
  type        = list(string)
  default     = []
}

variable "instance_type" {
  description = "EC2 instance type for the app ASG."
  type        = string
  default     = "t3.micro"
}

variable "asg_min" {
  description = "Minimum healthy app instances (use 2 for real HA demos)."
  type        = number
  default     = 2
}

variable "asg_desired" {
  description = "Desired app instances."
  type        = number
  default     = 2
}

variable "asg_max" {
  description = "Maximum app instances under load."
  type        = number
  default     = 4
}

variable "db_instance_class" {
  description = "RDS instance class."
  type        = string
  default     = "db.t3.micro"
}

variable "db_multi_az" {
  description = <<-EOT
    Enable RDS Multi-AZ. Leave false for day-to-day lab cost.
    Flip to true for the failover demo day, screenshot, then set false again.
  EOT
  type        = bool
  default     = false
}

variable "db_name" {
  description = "Initial database name."
  type        = string
  default     = "appdb"
}

variable "db_username" {
  description = "Master username (password is generated and stored in Secrets Manager)."
  type        = string
  default     = "appadmin"
}

variable "enable_nat_gateway" {
  description = "One NAT Gateway for private app egress (patching, Secrets Manager). Cost ~₹2,700/month if left on."
  type        = bool
  default     = true
}

variable "enable_cloudfront_waf" {
  description = "Create CloudFront + WAF in front of the ALB and S3 static origin."
  type        = bool
  default     = true
}

variable "enable_alb_https" {
  description = "If true, requires alb_certificate_arn and adds HTTPS listener + redirect."
  type        = bool
  default     = false
}

variable "alb_certificate_arn" {
  description = "ACM cert ARN in the same region as the ALB (ap-south-1). Only used when enable_alb_https is true."
  type        = string
  default     = ""
}

variable "cpu_target_value" {
  description = "ASG target-tracking CPU percent."
  type        = number
  default     = 60
}
