# Changelog

One entry per sprint. Include the month-to-date cloud cost.

## Sprint 0 (2026-12-17)

- Repo template: uv, ruff, mypy (strict), pytest, pre-commit (ruff, gitleaks), Makefile, Dockerfile.
- CI on pull requests (lint, types, tests, `terraform fmt`/`validate`, `docker build`). Deploy on merge to `main` through GitHub OIDC, no long-lived AWS keys.
- Terraform bootstrap in `infra/bootstrap/`: S3 state bucket, GitHub OIDC provider, `github-actions-deploy` role. Its state is stored in the bucket.
- Branch protection on `main`: pull request and `ci` check required.
- Deviations from the plan:
  - Region is `eu-north-1`, not `eu-west-1`, because the account is limited to it.
  - No IAM user: the account has no IAM Identity Center or console-capable IAM users, so the CLI uses `aws login` with an assumed role.
  - The OIDC trust uses GitHub's immutable subject (`repo:<owner>@<id>/*`).
  - Cost allocation tags skipped (not available on this plan).
  - GitHub over HTTPS, no SSH key.
- Month-to-date cloud cost: 0.00 USD
