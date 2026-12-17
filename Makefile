.PHONY: setup lint test run deploy destroy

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

# Terraform targets: point at the environment root module.
deploy:
	terraform -chdir=infra/envs/dev init
	terraform -chdir=infra/envs/dev apply

destroy:
	terraform -chdir=infra/envs/dev destroy
