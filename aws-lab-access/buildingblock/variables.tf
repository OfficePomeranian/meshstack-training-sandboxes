variable "account_id" {
  type        = string
  description = "ID of the trainee's AWS account, set by meshStack from the tenant."
}

variable "assume_role_name" {
  type        = string
  description = "Role the backplane assumes in the trainee's account. In likvid-prod, only this role may create IAM users (SCP likvid-prod-DenyCreateIAMUser)."
  default     = "LikvidBuildingBlockServiceRole"
}

variable "region" {
  type        = string
  description = "Region of the lab bucket."
  default     = "eu-central-1"
}

variable "lab" {
  type        = string
  description = "Lab whose files are uploaded to the lab bucket: a folder name under labs/."
  default     = "s3-basics"

  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.lab))
    error_message = "Use lowercase letters, digits and dashes."
  }
}

variable "trainee_policy_arns" {
  type        = list(string)
  description = "Managed policies attached to the trainee's IAM user. The landing zone's SCPs still apply on top."
  default     = ["arn:aws:iam::aws:policy/PowerUserAccess"]
}
