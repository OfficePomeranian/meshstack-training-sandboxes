variable "aws_profile" {
  type        = string
  description = "AWS CLI profile for the account that hosts the training site."
}

variable "aws_account_id" {
  type        = string
  description = "That account's ID, so an apply with the wrong profile fails instead of creating resources elsewhere."
}

variable "region" {
  type    = string
  default = "eu-central-1"
}

variable "trainees" {
  type        = map(string)
  description = "Trainee users: user name (also the sandbox name, so lowercase letters, digits and dashes) to display name."
  default = {
    alex = "Alex Trainee"
    sam  = "Sam Trainee"
    kim  = "Kim Trainee"
  }

  validation {
    condition     = alltrue([for name in keys(var.trainees) : can(regex("^[a-z0-9][a-z0-9-]{0,11}$", name))])
    error_message = "Trainee user names must be 1-12 lowercase letters, digits or dashes, starting with a letter or digit."
  }
}
