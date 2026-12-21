variable "meshstack_profile" {
  type        = string
  description = "meshstack CLI profile used to log in."
  default     = "likvid-bank-demo"
}

variable "workspace_identifier" {
  type        = string
  description = "Workspace this configuration creates. It owns the definitions, and the training site orders sandboxes in it."
  default     = "training-site"
}

variable "admin_workspace_identifier" {
  type        = string
  description = "A workspace in which your login has a role. The provider acts from there to create the workspace above."
  default     = "likvid-cloud"
}

variable "workspace_manager" {
  type        = string
  description = "Your meshStack username (email). Becomes Workspace Manager, so the provider can act in the new workspace. Set it in a git-ignored *.tfvars file."
}

variable "security_contact" {
  type        = string
  description = "Email for the mandatory SecurityContact workspace tag. Set it in a git-ignored *.tfvars file."
}

variable "site_api_key_expires_at" {
  type        = string
  description = "Expiry date of the training site's API key."
  default     = "2027-01-31"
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
    platform_uuid          = "a73f79d1-d2f4-11ed-8b54-0e0c9ab060b8" # likvid-cloud / aws
    landing_zone_name      = "likvid-aws-dev"
    landing_zone_clearance = "cloud-native"
    # Empty: no budget alert. AWS Budget Alert v2 (578948a2-36ca-473d-8173-0de9fac32d4b) declares
    # contact_emails as a string while its module expects a list, so every run of it fails.
    budget_alert_definition_version_uuid = ""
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
