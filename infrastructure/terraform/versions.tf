terraform {
  required_version = ">= 1.9.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # State is local for this lab (no remote backend resources have been
  # created). *.tfstate is gitignored and must never be committed.
}
