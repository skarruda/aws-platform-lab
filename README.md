# aws-platform-lab

A small, incremental AWS platform built **only with Terraform** and delivered by
**GitHub Actions** (OIDC, no static credentials). Each phase adds one capability
and documents the trade-offs, so the repo doubles as a practice ground and a
portfolio.

> Status: **Phase 1-3** (remote state, static site on S3 + CloudFront, CI/CD).

## Architecture

```mermaid
flowchart LR
  dev([Developer]) -->|pull request| gha[GitHub Actions]
  gha -->|OIDC, short-lived creds| iam[IAM roles: plan / apply]
  gha -->|terraform plan / apply| aws[(AWS account)]
  user([Visitor]) -->|HTTPS| cf[CloudFront]
  cf -->|OAC, SigV4| s3[(Private S3 bucket)]
  gha -.->|remote state + lockfile| state[(S3 state bucket)]
```

## Repository layout

```
bootstrap/          State bucket, GitHub OIDC provider, deploy roles, budget (local state, applied once)
modules/static-site Reusable module: private S3 + CloudFront (OAC) + uploaded files
envs/dev/           Environment that consumes the module (remote state)
app/                The sample static site
.github/workflows/  plan on PR, apply on merge to main, manual destroy
```

## Prerequisites

- Terraform >= 1.10 (needed for native S3 state locking, `use_lockfile`)
- AWS CLI v2 and credentials for a **dedicated lab account** (SSO or temporary
  credentials; do not use the root user)
- A GitHub repository (this one) with Actions enabled

## Getting started

### 1. Bootstrap (once, from your machine)

```bash
cd bootstrap
cp terraform.tfvars.example terraform.tfvars   # set github_repo and budget_email
terraform init
terraform apply
terraform output github_repository_variables
```

Confirm the Budgets e-mail subscription that AWS sends you.

### 2. Configure GitHub

In **Settings -> Secrets and variables -> Actions -> Variables**, create the four
repository variables printed by the last command (`AWS_REGION`, `TF_STATE_BUCKET`,
`AWS_PLAN_ROLE_ARN`, `AWS_APPLY_ROLE_ARN`). They are not secrets.

Recommended: protect `main` and require the `terraform-plan` check on pull requests.

### 3. First deploy (from your machine)

```bash
cd envs/dev
cp backend.hcl.example backend.hcl             # put your state bucket name in it
terraform init -backend-config=backend.hcl
terraform plan
terraform apply
terraform output site_url
```

### 4. Day-to-day flow

1. Branch, change `app/` or Terraform, open a PR -> `terraform-plan` runs fmt,
   validate, TFLint, Checkov and comments the plan.
2. Merge to `main` -> `terraform-apply` applies and invalidates the CloudFront cache.

### 5. Destroy (do this when you are done testing)

```bash
cd envs/dev && terraform destroy
```

or run the **terraform-destroy** workflow manually (type `destroy`). Keep
`bootstrap/`: it holds the state bucket and the OIDC trust.

Optional: move the bootstrap state into the bucket it created by adding an
`s3` backend block to `bootstrap/` and running `terraform init -migrate-state`.

## Cost

Phases 1-3 cost cents per month (tiny S3 objects, CloudFront within its free
allowance, public-repo Actions are free). The monthly budget in `bootstrap/` is
**gross** (credits excluded) so you are warned even while credits absorb the bill.
Later phases (ALB, Fargate) are billed hourly: apply, test, destroy.

## Design decisions

| Decision | Why | Alternative |
|---|---|---|
| OIDC instead of access keys | Short-lived credentials, nothing to rotate or leak | IAM user keys in secrets |
| Separate plan and apply roles | PRs can only read; only `main` can change infra | One role for everything |
| S3 native locking (`use_lockfile`) | No DynamoDB table to run or pay for | S3 + DynamoDB lock table |
| CloudFront **OAC** | Current AWS recommendation, supports SSE-KMS, SigV4 | OAI (legacy) |
| Bucket stays private | Only the distribution can read, via `AWS:SourceArn` | S3 website hosting (public) |
| Files uploaded by Terraform | One tool, clean `destroy`, good for a small site | `aws s3 sync` in the pipeline |
| Cache invalidation in the pipeline | Fresh content after each deploy | Versioned file names |

## Known findings (accepted in this phase)

Checkov runs in non-blocking mode and reports, among others: no WAF, no
CloudFront access logging, no custom domain/TLS policy (the default CloudFront
certificate pins the minimum TLS version), no S3 replication/versioning on the
site bucket. They are deliberate lab simplifications and are on the roadmap.

## What I would change in production

- Replace `AdministratorAccess` on the apply role with a least-privilege policy per
  stack plus a permissions boundary.
- Separate AWS accounts for dev/prod (AWS Organizations, SCPs, IAM Identity Center).
- Custom domain with ACM + Route 53, WAF, CloudFront and S3 access logs.
- Use GitHub Environments with required reviewers for prod applies.
- Pin and review provider/module versions through Dependabot or Renovate.

## Roadmap

- [x] Phase 1: remote state + budget + OIDC roles (`bootstrap/`)
- [x] Phase 2: static site on S3 + CloudFront (`modules/static-site`)
- [x] Phase 3: CI/CD with plan on PR and apply on merge
- [ ] Phase 4: containerized Node.js app on ECS Fargate behind an ALB (ECR, CloudWatch alarms)
- [ ] Phase 5: dev/prod separation, tagging policy, Secrets Manager, multi-account design
