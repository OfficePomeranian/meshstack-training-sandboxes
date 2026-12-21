# ---------------------------------------------------------------------------
# Inputs set by meshStack from the order context
# ---------------------------------------------------------------------------

variable "workspace_identifier" {
  type        = string
  description = "Workspace that orders the sandbox. The sandbox project is created in it."
}

variable "creator" {
  type = object({
    type        = string
    identifier  = string
    displayName = string
    username    = optional(string)
    email       = optional(string)
    euid        = optional(string)
  })
  description = "The person who ordered the sandbox. Becomes Project Admin and the default budget alert recipient."
}

# ---------------------------------------------------------------------------
# Inputs the trainee fills in (name) and budget settings the platform team fixes
# ---------------------------------------------------------------------------

variable "name" {
  type        = string
  description = "Short name of the sandbox, e.g. your initials or the course cohort. Lowercase letters, digits and dashes."

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]{0,11}$", var.name))
    error_message = "Use 1-12 lowercase letters, digits or dashes, starting with a letter or digit."
  }
}

variable "monthly_budget_amount" {
  type        = number
  description = "Monthly budget for the sandbox in USD. Alerts fire at 80 % actual and 100 % forecasted spend."
  default     = 50
}

variable "budget_contact_emails" {
  type        = string
  description = "Comma-separated email addresses that receive budget alerts. Set statically by the platform team; empty means the person who ordered the sandbox."
  default     = ""
}

# ---------------------------------------------------------------------------
# Inputs the platform team sets statically in the building block definition
# ---------------------------------------------------------------------------

variable "platform_ref" {
  type = object({
    uuid = string
    kind = optional(string, "meshPlatform")
  })
  description = "The meshPlatform the sandbox tenant is created on."
}

variable "landing_zone_ref" {
  type = object({
    name = string
    kind = optional(string, "meshLandingZone")
  })
  description = "The landing zone the sandbox tenant is created in."
}

variable "budget_alert_definition_version_uuid" {
  type        = string
  default     = ""
  description = "UUID of the released Budget Alert building block definition version that is added to the sandbox tenant. Empty adds no budget alert."
}

variable "project_tags" {
  type        = map(list(string))
  description = "Tags for the sandbox project. projectOwner is filled in with the creator's name."
  default     = {}
}

# ---------------------------------------------------------------------------
# Optional lab access, for sandboxes ordered through the meshStack API by a training site
# ---------------------------------------------------------------------------

variable "lab_access_definition_version_uuid" {
  type        = string
  description = "UUID of the released Lab Access building block definition version. Empty orders no lab access."
  default     = ""
}

variable "lab" {
  type        = string
  description = "Lab whose files the Lab Access building block puts into the sandbox."
  default     = "s3-basics"
}
