# Highly Available 3-Tier Web Platform on AWS

Multi-AZ application platform for a PHP web app:

**CloudFront + WAF → ALB → Auto Scaling EC2 (private) → RDS MySQL (private)**  
Static assets on **private S3** via Origin Access Control.

Built entirely with **Terraform**. Swap `app/` for your real PHP application when ready.

![AWS](https://img.shields.io/badge/Cloud-AWS-FF9900)
![Terraform](https://img.shields.io/badge/IaC-Terraform-7B42BC)
![Region](https://img.shields.io/badge/Region-ap--south--1-blue)
![License](https://img.shields.io/badge/License-Personal-lightgrey)

**Docs:** [Architecture](docs/architecture.md) · [Failure tests](docs/FAILURE-TESTS.md) · [Disaster recovery](docs/DISASTER-RECOVERY.md) · [Cost](COST.md) · [Teardown](TEARDOWN.md)

---

## Architecture

![HA 3-Tier Web Platform](docs/architecture.png)

| Step | What happens |
|---|---|
| 1 | User hits CloudFront (HTTPS) |
| 2 | WAF inspects the request |
| 3 | Dynamic traffic goes to the ALB |
| 4 | ALB routes to a healthy PHP EC2 in the ASG |
| 5 | PHP talks to RDS MySQL (private) |
| 6 | `/static/*` is served from private S3 (OAC) |
| 7 | DB password comes from Secrets Manager |

```
Internet → CloudFront + WAF (HTTPS)
              ├─ /static/* → S3 (private, OAC)
              └─ /*        → ALB (public subnets, 2 AZs)
                                → EC2 PHP ASG (private app subnets)
                                → RDS MySQL (private DB subnets)
```

| Tier | What’s there |
|---|---|
| Edge | CloudFront, WAF (Common Rule Set + SQLi + rate limit) |
| Public | ALB only |
| App (private) | ASG min 2 / max 4, CPU target tracking, IMDSv2, no SSH |
| DB (private) | RDS MySQL, Secrets Manager, Multi-AZ toggle for demo day |
| Ops | VPC Flow Logs, CloudWatch dashboard + alarms, SSM Session Manager |

**Cost trade-off:** one NAT Gateway (egress SPOF) — documented in [COST.md](COST.md). Destroy when idle.

---

## Why this project

Shows you can **run an application platform** that survives instance loss and (on demo day) database failover — not only set up accounts and security.

Replace `app/` with a real PHP app (including something from your day job) and the story becomes unique: you know both the code and the AWS platform under it.

---

## Repository layout

```
aws-ha-3tier-platform/
├── app/                    Demo PHP app (health + home page)
├── terraform/              Full stack (network → edge → data → compute)
├── docs/
│   ├── architecture.png    Diagram
│   ├── architecture.md
│   ├── FAILURE-TESTS.md
│   └── DISASTER-RECOVERY.md
├── COST.md
├── TEARDOWN.md
└── .github/workflows/      terraform fmt + validate (no AWS creds)
```

---

## Deploy

### Prerequisites

- AWS account + CLI configured  
- Terraform ≥ 1.6  
- Budget alert before `apply` (NAT is not free)  
- Read [COST.md](COST.md)

### Apply

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars
# edit: owner = "your-name"

terraform init
terraform plan
terraform apply
```

After apply:

```bash
terraform output alb_url
terraform output cloudfront_url
```

Open the **CloudFront URL** (HTTPS). Confirm the page shows instance id + AZ. Terminate that instance — the ASG should replace it and the site should stay up.

### Lab vs demo day

| Setting | Daily lab | Failover demo |
|---|---|---|
| `db_multi_az` | `false` | `true` for a few hours, then off |
| `enable_nat_gateway` | `true` | `true` |
| Destroy when idle | **Yes** | **Yes** |

```bash
terraform destroy
```

---

## Prove it (resume credibility)

Follow [docs/FAILURE-TESTS.md](docs/FAILURE-TESTS.md):

1. Terminate one EC2 — site stays up  
2. Stop Apache on one host — traffic shifts  
3. RDS reboot-with-failover (Multi-AZ day) — measure seconds  
4. Load test — ASG scales toward 4  

Write measured numbers into [docs/DISASTER-RECOVERY.md](docs/DISASTER-RECOVERY.md).

---

## Resume bullets (fill brackets after tests)

> **Highly Available 3-Tier Web Platform on AWS**  
> - Multi-AZ VPC with public / private-app / private-DB tiers, security group chaining by ID, ALB + ASG (min 2 / max 4), RDS MySQL, Secrets Manager.  
> - Edge: CloudFront + WAF + private S3 (OAC). App tier has no public IP and no SSH.  
> - Validated: instance termination recovered with [zero] user-facing errors; RDS Multi-AZ failover ~[__]s; scale-out under load to [__] instances.  
> - Full stack in Terraform; destroy/apply rebuild verified.

---

## Honest limits

- One NAT Gateway (cost vs HA)  
- Default CloudFront certificate (`*.cloudfront.net`) until you add a domain + ACM  
- Demo PHP app — replace with your real app when ready  
- CI validates Terraform only; it does not apply to AWS (OIDC apply is Project 3)

---

## Author

**Adarsh Kumar Singh** — Cloud / CloudOps  
[LinkedIn](https://www.linkedin.com/in/geeksadarsh03) · [GitHub](https://github.com/GeeksAdarsh)
