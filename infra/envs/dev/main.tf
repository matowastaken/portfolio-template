terraform {
  required_version = ">= 1.10"

  # The bucket is passed at init time (-backend-config="bucket=...") so the
  # account ID stays out of this public repo. See the Makefile.
  backend "s3" {
    key          = "template/dev/terraform.tfstate"
    region       = "eu-north-1"
    use_lockfile = true
    encrypt      = true
  }
}
