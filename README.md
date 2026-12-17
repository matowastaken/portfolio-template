# template

Starting point for every portfolio project: what it is, why, architecture diagram, how to run, costs, results.

## Use this template for a new project

Do these once per project. Prerequisites: [uv](https://docs.astral.sh/uv/), Docker, Terraform >= 1.10, AWS CLI v2, GitHub CLI (`gh`), and an AWS account already bootstrapped (see step 6).

1. **Create the repo.** `gh repo create <project> --template <owner>/portfolio-template --private --clone`, or click "Use this template" on GitHub. Repo variables and branch protection are not copied: steps 5 and 7 redo them.
2. **Rename the package** (`template` is a placeholder):
   - `pyproject.toml`: `name`, `description`, and the `[project.scripts]` entry (`<pkg> = "<pkg>:main"`).
   - Rename `src/template/` to `src/<pkg>/`.
   - `tests/unit/test_smoke.py`: the `from template import main` import.
   - `Dockerfile`: the `CMD` (`template` becomes `<pkg>`).
   - `Makefile`: the `run` target (`uv run <pkg>`).
   - Then run `uv sync` to refresh `uv.lock`.
3. **Set up the project.** `make setup` installs dependencies and the git hooks. `make lint` and `make test` must pass before you go on.
4. **Point Terraform at a state key.** In `infra/envs/dev/main.tf`, change `key` to `<project>/dev/terraform.tfstate`. The bucket is not in the file: the Makefile derives it from your AWS login, so `make plan` works once you are logged in (`aws login`).
5. **Allow GitHub to deploy.** Set the repo variable with the role ARN printed by the bootstrap (`deploy_role_arn`):
   `gh variable set AWS_ROLE_ARN --body <arn>`. Until it is set, `deploy.yml` is skipped.
6. **Bootstrap the AWS account (only the first time, for the whole account).** See `infra/bootstrap/README.md`. In project repos created from this template, delete `infra/bootstrap/` after the account is bootstrapped, so nobody runs it twice.
7. **Protect `main`.** Require a pull request and the `ci` check (Settings → Branches, or `gh api -X PUT repos/<owner>/<project>/branches/main/protection`).
8. **Make it yours.** Rewrite this README (what, why, architecture diagram, how to run, costs, results), reset `CHANGELOG.md`, and add Terraform tags (`Project`, `Env`, `Owner`, `ManagedBy`) in your provider's `default_tags`.

Region is `eu-north-1` in four places: the backend block, the `eun1` suffix in the `Makefile`, `deploy.yml`, and the bootstrap variable. Change all four together if you use another region.

`deploy.yml` only proves the OIDC login (`aws sts get-caller-identity`). Add the real deploy steps when the project has infrastructure.

## Run

```bash
make setup   # install dependencies and git hooks
make test
make lint
make plan    # terraform plan against the remote state
```

Python 3.12 is pinned in `.python-version`.
