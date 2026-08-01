# Teardown

NAT + ALB + RDS bill you while they exist. Destroy when you are done for the day.

```bash
cd terraform
terraform destroy -auto-approve
```

## If destroy fails

1. Empty the static bucket (versioned): delete object versions in console or:
   ```bash
   aws s3api delete-objects --bucket BUCKET --delete "$(aws s3api list-object-versions --bucket BUCKET --query '{Objects: Versions[].{Key:Key,VersionId:VersionId}}')"
   ```
2. Disable deletion protection on RDS if you turned it on.  
3. Delete ENIs stuck on security groups (rare).  
4. Re-run `terraform destroy`.

## After destroy

- [ ] NAT Gateway gone (EC2 → NAT gateways)  
- [ ] No ALB left  
- [ ] No RDS instance  
- [ ] CloudFront distribution Deployed → Disabled → Deleted (Terraform should handle; confirm)  
- [ ] Secrets Manager secret removed  

Check Billing → Cost Explorer the next day for leftovers.
