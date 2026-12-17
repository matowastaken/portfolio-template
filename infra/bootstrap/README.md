# Bootstrap (once per AWS account)

Creates the Terraform state bucket, the GitHub OIDC provider and the `github-actions-deploy` role.
Run it **once per AWS account**, from your laptop, never from CI. Projects created from this template do not run it again.

## First time (new AWS account)

```bash
cp terraform.tfvars.example terraform.tfvars   # fill in your GitHub owner and ID
terraform init && terraform apply              # state is local at this point
```

The first apply must be local because the state bucket does not exist yet.

## Move the state into the bucket (recommended, once)

```bash
cp backend.tf.example backend.tf               # git-ignored
terraform init -migrate-state -backend-config="bucket=tfstate-<account_id>-eun1"
```

The state now lives at `s3://tfstate-<account_id>-eun1/bootstrap/terraform.tfstate` (versioned, encrypted). The local `terraform.tfstate` can then be deleted. Do not `terraform destroy` this folder: the bucket holds its own state.

## Fresh clone, state already in the bucket

```bash
cp terraform.tfvars.example terraform.tfvars   # same values as before
cp backend.tf.example backend.tf
terraform init -backend-config="bucket=tfstate-<account_id>-eun1"
terraform plan                                 # should say "No changes"
```

## Lost state and no copy in the bucket

The resources still exist in AWS, but Terraform has forgotten them and a plain `apply` fails with "already exists". Rebuild the state by importing each one (with `terraform.tfvars` in place):

```bash
terraform init
terraform import aws_s3_bucket.tfstate tfstate-<account_id>-eun1
terraform import aws_s3_bucket_versioning.tfstate tfstate-<account_id>-eun1
terraform import aws_s3_bucket_server_side_encryption_configuration.tfstate tfstate-<account_id>-eun1
terraform import aws_s3_bucket_public_access_block.tfstate tfstate-<account_id>-eun1
terraform import aws_iam_openid_connect_provider.github arn:aws:iam::<account_id>:oidc-provider/token.actions.githubusercontent.com
terraform import aws_iam_role.github_actions_deploy github-actions-deploy
terraform import aws_iam_role_policy.state_access github-actions-deploy:tfstate-access
terraform plan                                 # should say "No changes"
```

## After applying

Set the repo variable `AWS_ROLE_ARN` (output `deploy_role_arn`) on every project repo. "Use this template" does not copy repo variables.

The account ID is never written in the repo: the bucket name is derived from your AWS login.
