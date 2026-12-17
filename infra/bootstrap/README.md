# Bootstrap (once per AWS account)

Creates the Terraform state bucket, the GitHub OIDC provider and the `github-actions-deploy` role.
Run it **once per AWS account**, from your laptop, never from CI. Projects created from this template do not run it again.

```bash
cp terraform.tfvars.example terraform.tfvars   # fill in your GitHub owner and ID
terraform init && terraform apply
```

- State is local (`terraform.tfstate`, git-ignored). Back it up, or move it into the bucket with `terraform init -migrate-state` after adding an S3 backend block.
- After applying, set the repo variable `AWS_ROLE_ARN` (output `deploy_role_arn`) on every project repo. "Use this template" does not copy repo variables.
- The account ID is never written in the repo: the bucket name is derived from your AWS login.
