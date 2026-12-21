variable "meshstack_profile" {
  type        = string
  description = "meshstack CLI profile used to log in."
  default     = "likvid-bank-demo"
}

variable "owning_workspace_identifier" {
  type        = string
  description = "Workspace that owns the definitions and in which the training site orders sandboxes."
  default     = "trainings-worksp"
}

variable "repository_url" {
  type        = string
  description = "Git repository the building block runner clones on every run."
}

variable "git_ref" {
  type        = string
  description = "Full commit SHA the runner checks out."
}

variable "bbd_draft" {
  type        = bool
  description = "Keep the definition versions as drafts. Drafts can be ordered in the owning workspace, which is all the training site needs."
  default     = true
}

variable "runner_uuid" {
  type        = string
  description = "Building block runner that executes the runs."
  default     = "04c83558-6c0d-462a-ac0c-6a2326565dc2" # meshcloud-hosted Runner (meshStack identity)
}

variable "bbd_tags" {
  type        = map(list(string))
  description = "Tags on the definitions (keys must be tag definitions for meshBuildingBlockDefinition)."
  default = {
    BB_Environment = ["training"]
  }
}

variable "lab_access_aws_access_key_id" {
  type        = string
  description = "Access key ID of likvid-prod-buildingblock-cf-deploy, the IAM user that may assume LikvidBuildingBlockServiceRole in landing zone accounts."
}

variable "lab_access_aws_secret_access_key" {
  type        = string
  sensitive   = true
  ephemeral   = true
  description = "Secret access key of that IAM user. Only sent to meshStack; never stored in state."
}

variable "lab_access_aws_secret_version" {
  type        = string
  description = "Change it to send a new secret access key to meshStack."
  default     = "1"
}

variable "aws_sandbox" {
  type = object({
    platform_uuid                        = string
    landing_zone_name                    = string
    landing_zone_clearance               = string
    budget_alert_definition_version_uuid = string
  })
  description = "Where the AWS sandbox lands; the same values as the aws entry of meshstack-integration's clouds."
  default = {
    platform_uuid                        = "a73f79d1-d2f4-11ed-8b54-0e0c9ab060b8" # likvid-cloud / aws
    landing_zone_name                    = "likvid-aws-dev"
    landing_zone_clearance               = "cloud-native"
    budget_alert_definition_version_uuid = "578948a2-36ca-473d-8173-0de9fac32d4b" # AWS Budget Alert v2
  }
}

variable "monthly_budget_amount" {
  type        = number
  description = "Monthly budget of every sandbox."
  default     = 50
}

variable "budget_contact_emails" {
  type        = string
  description = "Comma-separated recipients of every sandbox's budget alerts. Set it in a local, git-ignored *.tfvars file."
}

variable "project_tags" {
  type        = map(list(string))
  description = "Tags every sandbox project gets."
  default = {
    environment         = ["dev"]
    Schutzbedarf        = ["public"]
    ResponsibilityLevel = ["Beginner"]
  }
}
