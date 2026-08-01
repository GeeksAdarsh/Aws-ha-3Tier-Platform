# Disaster recovery notes

Fill the blanks after you run the failure tests. Empty numbers look fake on a resume.

## Measured numbers (lab)

| Metric | Value | How you measured it |
|---|---|---|
| **RPO** (data loss tolerance) | ___ minutes | RDS automated backup window + binlog retention (default 7-day backups) |
| **RTO** instance loss | ___ seconds | Terminate one EC2 → time until target healthy again |
| **RTO** RDS Multi-AZ failover | ___ seconds | Reboot with failover (only with `db_multi_az = true`) |

## What this design gives you

| Failure | Automatic? | Notes |
|---|---|---|
| One app instance dies | Yes — ASG + ALB health checks | Stateless app tier (uploads on S3) |
| One AZ app outage | Partial — ASG in remaining AZ | One NAT means egress from surviving AZ still works if NAT’s AZ is up |
| NAT AZ dies | **No** — SPOF by cost choice | Second NAT fixes this |
| RDS primary dies (Multi-AZ on) | Yes — synchronous standby | Standby does not serve reads |
| Region dies | **No** | Needs cross-region strategy below |

## DR patterns (know these for interviews)

| Pattern | What it means | This project |
|---|---|---|
| Backup & restore | Snapshots / automated backups, rebuild on demand | Default lab posture |
| Pilot light | Minimal core in another region, scale on disaster | Not built |
| Warm standby | Scaled-down copy always running elsewhere | Not built |
| Multi-site active-active | Full serve from multiple regions | Not built — overkill here |

**Choice for this lab:** backup & restore + in-region HA (ALB/ASG + optional RDS Multi-AZ).  
**Next step for real prod:** copy RDS snapshots cross-region weekly; document a runbook to stand up the Terraform stack in a second region.

## Cross-region snapshot idea (not automated here)

```bash
# Example only — run manually if you want evidence
aws rds create-db-snapshot --db-instance-identifier ha3tier-mysql --db-snapshot-identifier ha3tier-manual
aws rds copy-db-snapshot \
  --source-db-snapshot-identifier arn:aws:rds:ap-south-1:ACCOUNT:snapshot:ha3tier-manual \
  --target-db-snapshot-identifier ha3tier-manual-copy \
  --source-region ap-south-1 \
  --region ap-southeast-1
```
