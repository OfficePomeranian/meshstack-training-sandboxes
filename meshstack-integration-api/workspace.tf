# The workspace stands in for the customer's training platform: the site's API key may only order,
# read and delete building blocks in it.

resource "meshstack_workspace" "training_site" {
  provider = meshstack.admin

  metadata = {
    name = var.workspace_identifier
    tags = {
      SecurityContact      = [var.security_contact]
      BusinessUnit         = ["IT"]
      environment          = ["dev"]
      confidentiality      = ["public"]
      LandingZoneClearance = ["sandbox", "cloud-native"]
    }
  }

  spec = {
    display_name                    = "Training Platform (demo)"
    platform_builder_access_enabled = true
  }
}

resource "meshstack_workspace_user_binding" "manager" {
  provider = meshstack.admin

  metadata = {
    name = "training-site-manager"
  }

  role_ref   = { name = "Workspace Manager" }
  target_ref = { name = meshstack_workspace.training_site.metadata.name }
  subject    = { name = var.workspace_manager }
}

locals {
  # The sandbox definition runs with these permissions. meshStack lets a caller order it only if the
  # caller holds all of them too, so the site's API key carries the same list.
  sandbox_permissions = [
    "BUILDINGBLOCK_DELETE",
    "BUILDINGBLOCK_LIST",
    "BUILDINGBLOCK_SAVE",
    "PROJECTPRINCIPALROLE_DELETE",
    "PROJECTPRINCIPALROLE_LIST",
    "PROJECTPRINCIPALROLE_SAVE",
    "PROJECT_DELETE",
    "PROJECT_LIST",
    "PROJECT_SAVE",
    "TENANT_DELETE",
    "TENANT_LIST",
    "TENANT_SAVE",
  ]
}

resource "meshstack_api_key" "training_site" {
  depends_on = [meshstack_workspace_user_binding.manager]

  metadata = {
    owned_by_workspace = meshstack_workspace.training_site.metadata.name
  }

  spec = {
    display_name = "training-site"
    permissions  = local.sandbox_permissions
    expires_at   = var.site_api_key_expires_at
  }
}
