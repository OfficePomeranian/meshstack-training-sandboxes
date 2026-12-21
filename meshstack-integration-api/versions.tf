terraform {
  required_version = ">= 1.12.0"

  required_providers {
    meshstack = {
      source  = "meshcloud/meshstack"
      version = ">= 0.29.0, < 1.0.0"
    }
  }
}

# Log in once with: meshstack login --endpoint https://federation.demo.meshcloud.io
provider "meshstack" {
  profile   = var.meshstack_profile
  workspace = var.owning_workspace_identifier
}
