# AWS Cloud Labs

Hands-on AWS labs built with Terraform, Git and GitHub Actions, working
towards production-style cloud infrastructure. Each lab produces real,
deployable code and is torn down after use to control cost.

- **Region:** ap-southeast-1 (Singapore)
- **IaC:** Terraform, with remote state in S3 and locking (from TF-04)
- **CI/CD:** GitHub Actions with OIDC, no long-lived AWS keys (planned)
- **Access:** IAM Identity Center (SSO) only; no IAM users or access keys

Portfolio projects are kept in separate repositories (links added as they ship).

## Repository structure

```text
aws-cloud-labs/
├── setup/          # Account baseline and local toolchain
├── terraform/      # Terraform fundamentals
├── networking/     # VPC, routing, troubleshooting labs (planned)
├── iam-security/   # IAM policy evaluation, KMS, Secrets Manager (planned)
├── compute/        # EC2, ALB, ASG, RDS (planned)
├── serverless/     # Lambda, API Gateway, DynamoDB (planned)
└── operations/     # CloudWatch, Linux troubleshooting (planned)
```

## Lab index

| Unit   | Topic                                                 | Folder                                           | Status |
|--------|-------------------------------------------------------|--------------------------------------------------|--------|
| SET-01 | Account hardening: root MFA, Identity Center, Budgets | [`setup/`](setup/)                               | Done   |
| SET-02 | Local toolchain: AWS CLI SSO profile, Terraform, SSH  | —                                                | Done   |
| GIT-01 | Branch → commit → PR workflow                         | —                                                | Done   |
| TF-01  | Terraform basics: S3 bucket, plan/apply/destroy       | [`terraform/01-basics/`](terraform/01-basics/)   | Done   |
| TF-02  | Variables, locals, outputs, tfvars                    | [terraform/02-variables](terraform/02-variables) | Done |
| IAM-02 | Least-privilege roles for EC2 and Lambda in Terraform | [`iam/02-least-privilege-roles`](iam/02-least-privilege-roles/) | Done |
| TF-03 | State internals, `moved` rename, drift detection/revert, `import` blocks                         | [03-state](terraform/03-state/) | Done |
| TF-04 | Hardened S3 state bucket, migrating local state to remote, native S3 locking, lock test | [terraform/04-remote-state](terraform/04-remote-state/) | Done |
| IAM-01 | Policy evaluation: explicit deny, identity vs bucket policies, KMS key policy, kms:ViaService | [iam/01-policy-evaluation](iam/01-policy-evaluation/) | Done |
| NET-01 | VPC in Terraform | [networking/01-vpc](networking/01-vpc) | Done |
| TF-05 | Modules: VPC refactor into reusable module | [terraform/05-modules](terraform/05-modules) | Done |

## Cost safety

- AWS Budgets alerts (50/80/100% actual, 100% forecast) were set before any lab.
- Every lab ends with `terraform destroy` unless stated otherwise.
- NAT gateways, ALBs and RDS bill hourly even when idle.
