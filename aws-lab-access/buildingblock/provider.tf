# AWS_ACCESS_KEY_ID and AWS_SECRET_ACCESS_KEY of the backplane user come from the building block definition.
provider "aws" {
  region = var.region

  assume_role {
    role_arn     = "arn:aws:iam::${var.account_id}:role/${var.assume_role_name}"
    session_name = "training-lab-access"
  }
}
