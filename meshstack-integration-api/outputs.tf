output "aws_sandbox_definition" {
  description = "What the training site orders: definition UUID and the version to use."
  value = {
    uuid        = meshstack_building_block_definition.aws_sandbox.metadata.uuid
    version_ref = var.bbd_draft ? meshstack_building_block_definition.aws_sandbox.version_latest : meshstack_building_block_definition.aws_sandbox.version_latest_release
  }
}

output "cloud_sandbox_version_uuids" {
  description = "SANDBOX_DEFINITION_VERSION_UUID_<CLOUD> for the training site."
  value = {
    for cloud, definition in meshstack_building_block_definition.cloud_sandbox :
    cloud => var.bbd_draft ? definition.version_latest.uuid : definition.version_latest_release.uuid
  }
}

output "lab_access_definition" {
  description = "The Lab Access definition the sandbox orders as its child."
  value = {
    uuid        = meshstack_building_block_definition.lab_access.metadata.uuid
    version_ref = var.bbd_draft ? meshstack_building_block_definition.lab_access.version_latest : meshstack_building_block_definition.lab_access.version_latest_release
  }
}

output "training_site_api_key" {
  description = "Credentials for the training site: MESHSTACK_API_KEY and MESHSTACK_API_SECRET. Read the secret with tofu output -raw training_site_api_key_secret."
  value = {
    workspace = meshstack_workspace.training_site.metadata.name
    client_id = meshstack_api_key.training_site.status.client_id
  }
}

output "training_site_api_key_secret" {
  value     = meshstack_api_key.training_site.status.client_secret
  sensitive = true
}
