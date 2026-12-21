output "aws_sandbox_definition" {
  description = "What the training site orders: definition UUID and the version to use."
  value = {
    uuid        = meshstack_building_block_definition.aws_sandbox.metadata.uuid
    version_ref = var.bbd_draft ? meshstack_building_block_definition.aws_sandbox.version_latest : meshstack_building_block_definition.aws_sandbox.version_latest_release
  }
}

output "lab_access_definition" {
  description = "The Lab Access definition the sandbox orders as its child."
  value = {
    uuid        = meshstack_building_block_definition.lab_access.metadata.uuid
    version_ref = var.bbd_draft ? meshstack_building_block_definition.lab_access.version_latest : meshstack_building_block_definition.lab_access.version_latest_release
  }
}
