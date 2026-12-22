# Azure and GCP sandboxes for the training site: the subscription or project only. A trainee login,
# as Lab Access creates on AWS, needs identity rights in likvid's Entra tenant or Google organization.
resource "meshstack_building_block_definition" "cloud_sandbox" {
  for_each   = var.cloud_sandboxes
  depends_on = [meshstack_workspace_user_binding.manager]

  metadata = {
    owned_by_workspace = meshstack_workspace.training_site.metadata.name
    tags               = var.bbd_tags
  }

  spec = {
    display_name     = "Training Sandbox (${each.value.cloud_name}, API)"
    description      = "A sandbox ${each.value.tenant_noun}, ordered by the training site through the meshStack API."
    symbol           = each.value.symbol
    target_type      = "WORKSPACE_LEVEL"
    run_transparency = true
  }

  version_spec = {
    draft = var.bbd_draft

    runner_ref = {
      kind = "meshBuildingBlockRunner"
      uuid = var.runner_uuid
    }

    implementation = {
      terraform = {
        repository_url                 = var.repository_url
        repository_path                = "${each.key}-sandbox/buildingblock"
        ref_name                       = var.git_ref
        terraform_version              = "1.12.5"
        use_mesh_http_backend_fallback = true
      }
    }

    inputs = {
      workspace_identifier = {
        assignment_type = "WORKSPACE_IDENTIFIER"
        display_name    = "Workspace Identifier"
        type            = "STRING"
      }
      creator = {
        assignment_type = "AUTHOR"
        display_name    = "Creator"
        type            = "CODE"
      }
      name = {
        assignment_type                = "USER_INPUT"
        display_name                   = "Sandbox Name"
        description                    = "Short name, e.g. the trainee's ID. Used for the project name."
        type                           = "STRING"
        display_order                  = 1
        value_validation_regex         = "^[a-z0-9][a-z0-9-]{0,11}$"
        validation_regex_error_message = "Use 1-12 lowercase letters, digits or dashes, starting with a letter or digit."
      }
      monthly_budget_amount = {
        assignment_type = "STATIC"
        display_name    = "Monthly Budget"
        type            = "INTEGER"
        argument        = jsonencode(var.monthly_budget_amount)
      }
      budget_contact_emails = {
        assignment_type = "STATIC"
        display_name    = "Budget Alert Emails"
        type            = "STRING"
        argument        = jsonencode(var.budget_contact_emails)
      }
      platform_ref = {
        assignment_type = "STATIC"
        display_name    = "Platform Reference"
        type            = "CODE"
        argument        = jsonencode(jsonencode({ uuid = each.value.platform_uuid, kind = "meshPlatform" }))
      }
      landing_zone_ref = {
        assignment_type = "STATIC"
        display_name    = "Landing Zone Reference"
        type            = "CODE"
        argument        = jsonencode(jsonencode({ name = each.value.landing_zone_name, kind = "meshLandingZone" }))
      }
      budget_alert_definition_version_uuid = {
        assignment_type = "STATIC"
        display_name    = "Budget Alert Definition Version"
        type            = "STRING"
        argument        = jsonencode(each.value.budget_alert_definition_version_uuid)
      }
      project_tags = {
        assignment_type = "STATIC"
        display_name    = "Project Tags"
        type            = "CODE"
        argument        = jsonencode(jsonencode(merge(var.project_tags, { LandingZoneClearance = [each.value.landing_zone_clearance] })))
      }
    }

    outputs = {
      platform_tenant_id = {
        assignment_type = "NONE"
        display_name    = each.value.tenant_id_label
        type            = "STRING"
      }
      console_url = {
        assignment_type = "RESOURCE_URL"
        display_name    = "Open in ${each.value.cloud_name}"
        type            = "STRING"
      }
      summary = {
        assignment_type = "SUMMARY"
        display_name    = "Summary"
        type            = "STRING"
      }
    }

    permissions = local.sandbox_permissions
  }
}
