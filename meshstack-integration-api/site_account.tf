# A permanent AWS account for the training site itself (Cognito user pool, later its hosting),
# ordered through meshStack like the trainees' sandboxes, but owned by the platform team.
resource "meshstack_project" "site" {
  provider = meshstack

  metadata = {
    name               = "site-platform"
    owned_by_workspace = meshstack_workspace.training_site.metadata.name
  }
  spec = {
    display_name = "Training site platform"
    tags = merge(var.project_tags, {
      LandingZoneClearance = [var.aws_sandbox.landing_zone_clearance]
      projectOwner         = ["Training Platform (demo)"]
    })
  }

  depends_on = [meshstack_workspace_user_binding.manager]
}

resource "meshstack_project_user_binding" "site_admin" {
  metadata = {
    name = "site-platform-admin"
  }
  role_ref = {
    name = "Project Admin"
  }
  target_ref = meshstack_project.site.ref
  subject = {
    name = var.workspace_manager
  }
}

resource "meshstack_tenant" "site" {
  metadata = {
    owned_by_workspace = meshstack_workspace.training_site.metadata.name
    owned_by_project   = meshstack_project.site.metadata.name
  }
  spec = {
    platform_ref     = { uuid = var.aws_sandbox.platform_uuid, kind = "meshPlatform" }
    landing_zone_ref = { name = var.aws_sandbox.landing_zone_name, kind = "meshLandingZone" }
  }

  depends_on = [meshstack_project_user_binding.site_admin]
}

output "site_aws_account_id" {
  description = "AWS account of the training site's own infrastructure (training-site-infra)."
  value       = meshstack_tenant.site.spec.platform_tenant_id
}
