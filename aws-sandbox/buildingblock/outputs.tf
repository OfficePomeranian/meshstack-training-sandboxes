output "platform_tenant_id" {
  description = "ID of the AWS account in the sandbox."
  value       = meshstack_tenant.sandbox.spec.platform_tenant_id
}

output "console_url" {
  description = "Link to the AWS Console for the sandbox."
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

# Passed up from the Lab Access building block, so the training site reads one building block only.
# null when no lab access was ordered.

output "sign_in_url" {
  description = "AWS Console sign-in page of the sandbox account."
  value       = lookup(local.lab_access_outputs, "sign_in_url", null)
}

output "username" {
  description = "IAM user name of the trainee."
  value       = lookup(local.lab_access_outputs, "username", null)
}

output "password" {
  description = "Console password of the trainee."
  value       = lookup(local.lab_access_outputs, "password", null)
}

output "console_access_key_id" {
  description = "Access key of the trainee, for one-click console sign-in."
  value       = lookup(local.lab_access_outputs, "console_access_key_id", null)
}

output "console_secret_access_key" {
  description = "Secret of the trainee's access key, for one-click console sign-in."
  value       = lookup(local.lab_access_outputs, "console_secret_access_key", null)
}

output "bucket_url" {
  description = "AWS Console link to the lab bucket."
  value       = lookup(local.lab_access_outputs, "bucket_url", null)
}
