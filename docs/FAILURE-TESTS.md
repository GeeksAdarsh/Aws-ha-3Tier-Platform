# Failure injection checklist

Do these after `terraform apply` succeeds and the ALB shows two healthy targets.  
Fill in the measured times — those numbers go on your resume.

| # | Test | How | Expected | Measured |
|---|---|---|---|---|
| 1 | Terminate one EC2 | ASG → Instance management → Terminate | ASG launches replacement; ALB stops routing to dead target; site stays up | Time to healthy: ___ s |
| 2 | Break Apache on one host | SSM session → `systemctl stop httpd` | Target unhealthy; traffic to other AZ | Detection: ___ s |
| 3 | RDS failover | Only when `db_multi_az = true`. RDS → Actions → Reboot → Reboot with failover | Standby promoted; brief errors then recovery | Downtime: ___ s |
| 4 | AZ pressure | Deregister targets in one AZ from the target group (or stop instances in one subnet) | Other AZ serves all traffic | Errors observed? ___ |
| 5 | Load / scale-out | From a bastion or CloudShell: `ab -n 50000 -c 50 http://ALB/` or k6 | ASG grows toward max 4 at ~60% CPU | Scale-out latency: ___ |

## Commands worth keeping

```bash
# Target health
aws elbv2 describe-target-health \
  --target-group-arn "$(terraform output -raw # use console ARN)" \
  --region ap-south-1

# ASG activity
aws autoscaling describe-scaling-activities \
  --auto-scaling-group-name "$(terraform output -raw asg_name)" \
  --max-records 10
```

## Screenshots to capture

1. Target group: 2 healthy targets in 2 AZs  
2. ASG activity history after terminate-and-replace  
3. RDS event log for failover (demo day)  
4. CloudWatch dashboard during load test  
5. CloudFront URL loading over HTTPS + S3 direct URL returning AccessDenied  
