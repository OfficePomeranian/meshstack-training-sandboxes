terraform {
  required_version = ">= 1.12.0"

  required_providers {
    meshstack = {
      source  = "meshcloud/meshstack"
      version = ">= 0.29.0, < 1.0.0"
    }
  }
}

# Log in once with: meshstack login -p likvid-bank-demo --endpoint https://federation.demo.meshcloud.io
# A browser login acts in one workspace per provider block: the default block acts in the workspace
# this configuration creates, so it works only once the binding in workspace.tf exists.
provider "meshstack" {
  profile   = var.meshstack_profile
  workspace = var.workspace_identifier
}

provider "meshstack" {
  alias     = "admin"
  profile   = var.meshstack_profile
  workspace = var.admin_workspace_identifier
}
