output "platform_tenant_id" {
  description = "ID of the Azure subscription in the sandbox."
  value       = meshstack_tenant.sandbox.spec.platform_tenant_id
}

output "console_url" {
  description = "Link to the Azure Portal for the sandbox."
  value       = local.console_url
}

output "summary" {
  description = "Markdown summary shown to the trainee in meshStack."
  value = templatefile("${path.module}/SUMMARY.md.tftpl", {
    workspace_identifier  = var.workspace_identifier
    project_name          = meshstack_project.sandbox.metadata.name
    tenant_uuid           = meshstack_tenant.sandbox.metadata.uuid
    platform_tenant_id    = meshstack_tenant.sandbox.spec.platform_tenant_id
    budget_alert_uuid     = one(meshstack_building_block.budget_alert[*].metadata.uuid)
    monthly_budget_amount = var.monthly_budget_amount
    contact_emails        = join(", ", local.contact_emails)
    console_url           = local.console_url
  })
}
