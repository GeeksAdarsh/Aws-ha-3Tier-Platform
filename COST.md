# Cost notes — HA 3-tier lab

Region: `ap-south-1`. Indicative only — confirm in the Pricing Calculator.

## What burns money if you leave it on

| Item | Rough cost | Control |
|---|---|---|
| **NAT Gateway** | ~$0.045/hr + data ≈ **₹2,500–3,000/month** | One NAT only; destroy stack when idle |
| **RDS Multi-AZ** | ~2× Single-AZ | Keep `db_multi_az = false` except demo day |
| **ALB** | ~$0.0225/hr + LCU | Needed for the project — destroy when done |
| **CloudFront + WAF** | Usually low at lab traffic; WAF has minimums | Set `enable_cloudfront_waf = false` if practising network-only |
| **2× t3.micro** | Free tier eligible if still in FT window | Keep `t3.micro` |
| **RDS db.t3.micro Single-AZ 20 GB gp3** | Modest | Default |

## Lab mode (recommended day-to-day)

```hcl
db_multi_az           = false
enable_nat_gateway    = true
enable_cloudfront_waf = true
asg_desired           = 2
```

**Rule:** apply → screenshot / test → `terraform destroy` the same day when possible. NAT left for a weekend is how surprise bills happen.

## Demo day (failover evidence)

1. `db_multi_az = true` → apply  
2. Failover test + screenshots  
3. `db_multi_az = false` → apply the same day  

## Why we still use a NAT here (unlike Project 1)

Project 1 avoided NAT by putting lab EC2 in a public subnet with **zero inbound**.  
Project 2 needs a **real private app tier** (no public IP) so the architecture matches production interviews. Private instances need outbound path for `dnf`, SSM endpoints (or NAT), and Secrets Manager — hence one NAT, documented as a cost trade-off.
