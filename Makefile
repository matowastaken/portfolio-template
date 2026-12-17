.PHONY: setup lint test run plan deploy destroy

setup:
	uv sync
	uv run pre-commit install

lint:
	uv run ruff check
	uv run ruff format --check
	uv run mypy

test:
	uv run pytest

run:
	uv run template

# Terraform targets: state bucket name is derived from the logged-in AWS account.
TF_BUCKET = tfstate-$(shell aws sts get-caller-identity --query Account --output text)-eun1
TF_INIT = terraform -chdir=infra/envs/dev init -reconfigure -backend-config="bucket=$(TF_BUCKET)"

plan:
	$(TF_INIT)
	terraform -chdir=infra/envs/dev plan

deploy:
	$(TF_INIT)
	terraform -chdir=infra/envs/dev apply

destroy:
	$(TF_INIT)
	terraform -chdir=infra/envs/dev destroy
