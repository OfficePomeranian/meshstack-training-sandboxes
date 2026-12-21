output "site_env" {
  description = "Lines for training-site/.env.local."
  value       = <<-EOT
    COGNITO_REGION=${var.region}
    COGNITO_USER_POOL_ID=${aws_cognito_user_pool.trainees.id}
    COGNITO_CLIENT_ID=${aws_cognito_user_pool_client.site.id}
  EOT
}

output "trainee_passwords" {
  description = "Password per trainee user. Read with: tofu output -json trainee_passwords"
  value       = { for name, password in random_password.trainee : name => password.result }
  sensitive   = true
}
