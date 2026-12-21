# Definitions for a training site that orders sandboxes through the meshStack API instead of the
# marketplace. They live in a workspace of their own and leave ../meshstack-integration unchanged.

resource "meshstack_building_block_definition" "lab_access" {
  depends_on = [meshstack_workspace_user_binding.manager]

  metadata = {
    owned_by_workspace = meshstack_workspace.training_site.metadata.name
    tags               = var.bbd_tags
  }

  spec = {
    display_name        = "Training Lab Access (AWS)"
    description         = "A console login and the lab files for a trainee, in the trainee's sandbox AWS account."
    symbol              = "https://raw.githubusercontent.com/meshcloud/meshstack-hub/main/modules/aws/logo.svg"
    target_type         = "TENANT_LEVEL"
    supported_platforms = [{ name = "AWS" }]
    run_transparency    = true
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
        repository_path                = "aws-lab-access/buildingblock"
        ref_name                       = var.git_ref
        terraform_version              = "1.12.5"
        use_mesh_http_backend_fallback = true
        pre_run_script                 = file("${path.module}/../aws-lab-access/buildingblock/prerun.sh")
      }
    }

    inputs = {
      account_id = {
        assignment_type = "PLATFORM_TENANT_ID"
        display_name    = "AWS Account ID"
        type            = "STRING"
      }
      TARGET_ACCOUNT_ID = {
        assignment_type = "PLATFORM_TENANT_ID"
        display_name    = "AWS Account ID for the pre-run script"
        type            = "STRING"
        is_environment  = true
      }
      TARGET_ROLE_NAME = {
        assignment_type = "STATIC"
        display_name    = "Role assumed in the account"
        type            = "STRING"
        is_environment  = true
        argument        = jsonencode("LikvidBuildingBlockServiceRole")
      }
      AWS_ACCESS_KEY_ID = {
        assignment_type = "STATIC"
        display_name    = "Backplane access key ID"
        type            = "STRING"
        is_environment  = true
        argument        = jsonencode(var.lab_access_aws_access_key_id)
      }
      AWS_SECRET_ACCESS_KEY = {
        assignment_type = "STATIC"
        display_name    = "Backplane secret access key"
        type            = "STRING"
        is_environment  = true
        sensitive = {
          argument = {
            secret_value   = var.lab_access_aws_secret_access_key
            secret_version = var.lab_access_aws_secret_version
          }
        }
      }
      lab = {
        assignment_type = "USER_INPUT"
        display_name    = "Lab"
        description     = "Lab whose files are put into the sandbox."
        type            = "STRING"
        default_value   = jsonencode("s3-basics")
      }
    }

    outputs = {
      sign_in_url = {
        assignment_type = "RESOURCE_URL"
        display_name    = "Sign in to the AWS Console"
        type            = "STRING"
      }
      username = {
        assignment_type = "NONE"
        display_name    = "User name"
        type            = "STRING"
      }
      password = {
        assignment_type = "NONE"
        display_name    = "Password"
        type            = "STRING"
      }
      console_access_key_id = {
        assignment_type = "NONE"
        display_name    = "Console Access Key ID"
        type            = "STRING"
      }
      console_secret_access_key = {
        assignment_type = "NONE"
        display_name    = "Console Secret Access Key"
        type            = "STRING"
      }
      bucket_name = {
        assignment_type = "NONE"
        display_name    = "Lab bucket"
        type            = "STRING"
      }
      bucket_url = {
        assignment_type = "NONE"
        display_name    = "Open the lab bucket"
        type            = "STRING"
      }
      summary = {
        assignment_type = "SUMMARY"
        display_name    = "Summary"
        type            = "STRING"
      }
    }
  }
}

resource "meshstack_building_block_definition" "aws_sandbox" {
  depends_on = [meshstack_workspace_user_binding.manager]

  metadata = {
    owned_by_workspace = meshstack_workspace.training_site.metadata.name
    tags               = var.bbd_tags
  }

  spec = {
    display_name     = "Training Sandbox (AWS, API)"
    description      = "An AWS sandbox account with a trainee login and lab files, ordered by the training site through the meshStack API."
    symbol           = "https://raw.githubusercontent.com/meshcloud/meshstack-hub/main/modules/aws/logo.svg"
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
        repository_path                = "aws-sandbox/buildingblock"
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
      lab = {
        assignment_type = "USER_INPUT"
        display_name    = "Lab"
        type            = "STRING"
        display_order   = 2
        default_value   = jsonencode("s3-basics")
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
        argument        = jsonencode(jsonencode({ uuid = var.aws_sandbox.platform_uuid, kind = "meshPlatform" }))
      }
      landing_zone_ref = {
        assignment_type = "STATIC"
        display_name    = "Landing Zone Reference"
        type            = "CODE"
        argument        = jsonencode(jsonencode({ name = var.aws_sandbox.landing_zone_name, kind = "meshLandingZone" }))
      }
      budget_alert_definition_version_uuid = {
        assignment_type = "STATIC"
        display_name    = "Budget Alert Definition Version"
        type            = "STRING"
        argument        = jsonencode(var.aws_sandbox.budget_alert_definition_version_uuid)
      }
      lab_access_definition_version_uuid = {
        assignment_type = "STATIC"
        display_name    = "Lab Access Definition Version"
        type            = "STRING"
        argument        = jsonencode(var.bbd_draft ? meshstack_building_block_definition.lab_access.version_latest.uuid : meshstack_building_block_definition.lab_access.version_latest_release.uuid)
      }
      project_tags = {
        assignment_type = "STATIC"
        display_name    = "Project Tags"
        type            = "CODE"
        argument        = jsonencode(jsonencode(merge(var.project_tags, { LandingZoneClearance = [var.aws_sandbox.landing_zone_clearance] })))
      }
    }

    outputs = {
      platform_tenant_id = {
        assignment_type = "NONE"
        display_name    = "AWS Account ID"
        type            = "STRING"
      }
      console_url = {
        assignment_type = "NONE"
        display_name    = "Cloud Console"
        type            = "STRING"
      }
      sign_in_url = {
        assignment_type = "RESOURCE_URL"
        display_name    = "Sign in to the AWS Console"
        type            = "STRING"
      }
      username = {
        assignment_type = "NONE"
        display_name    = "User name"
        type            = "STRING"
      }
      password = {
        assignment_type = "NONE"
        display_name    = "Password"
        type            = "STRING"
      }
      console_access_key_id = {
        assignment_type = "NONE"
        display_name    = "Console Access Key ID"
        type            = "STRING"
      }
      console_secret_access_key = {
        assignment_type = "NONE"
        display_name    = "Console Secret Access Key"
        type            = "STRING"
      }
      bucket_url = {
        assignment_type = "NONE"
        display_name    = "Open the lab bucket"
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
