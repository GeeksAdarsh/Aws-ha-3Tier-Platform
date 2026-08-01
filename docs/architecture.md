# Architecture — HA 3-Tier Web Platform

![HA 3-Tier Web Platform](architecture.png)

Regenerate: `python docs/src/architecture_aws.py` (from repo root; needs Graphviz + `diagrams`).

## What this is

A classic three-tier web platform across two Availability Zones in `ap-south-1`:

1. **Edge** — CloudFront + WAF (HTTPS) → ALB in public subnets  
2. **App** — Auto Scaling Group of PHP/Apache EC2 in **private** subnets  
3. **Data** — RDS MySQL in **private DB** subnets (no internet route)

Static files live in a private S3 bucket, served only through CloudFront OAC.

## Why private app + DB tiers

The technical difference between public and private is only the **route table**:

- Public subnet → route `0.0.0.0/0` to an Internet Gateway  
- Private app subnet → route `0.0.0.0/0` to a NAT Gateway (outbound only)  
- Private DB subnet → **no** `0.0.0.0/0` route at all  

App and DB instances have no public IPs. You cannot SSH to them from the internet. Patching and Secrets Manager calls go out through NAT. Day-to-day shell access is Systems Manager Session Manager (instance profile).

## Security group chain (interview detail)

```
Internet → ALB SG (80/443)
              ↓ (SG reference, not CIDR)
           App SG (80)
              ↓ (SG reference)
           DB SG (3306)
```

Referencing security group IDs means only that tier can talk — not “anything in the VPC CIDR.”

## One NAT Gateway — deliberate SPOF

A second NAT in AZ-b would make egress HA. It also roughly doubles NAT cost (~₹2,700/month each). For this lab we run **one NAT** and document it. Say that out loud in interviews — it shows you understand HA vs cost.

## RDS Multi-AZ flag

`db_multi_az` defaults to `false` so the lab does not burn money every day. On demo day:

1. Set `db_multi_az = true` and apply  
2. Reboot with failover, measure downtime  
3. Screenshot  
4. Set `false` again  

Multi-AZ is a **synchronous standby for HA** in the same region. It is not a read replica (replicas are async and serve reads).

## Request path (browser → database)

1. Client hits CloudFront HTTPS (`*.cloudfront.net` or your domain later)  
2. WAF evaluates managed + rate rules  
3. CloudFront forwards dynamic paths to the ALB origin (HTTP to ALB)  
4. ALB health-checks `/health.php`, forwards to a healthy target in either AZ  
5. PHP on EC2 reads DB credentials from Secrets Manager (cached in `config.local.php` at boot)  
6. PDO connects to RDS on 3306 inside the VPC  

`/static/*` is served from S3 via OAC — bucket stays private.

## Related

- Failure injection: [`FAILURE-TESTS.md`](FAILURE-TESTS.md)  
- DR notes: [`DISASTER-RECOVERY.md`](DISASTER-RECOVERY.md)  
- Cost: [`../COST.md`](../COST.md)
