# Trainees of the training site. Only an admin creates users: the site can order AWS accounts, so
# nobody may sign themselves up.
resource "aws_cognito_user_pool" "trainees" {
  name                = "training-site-trainees"
  deletion_protection = "INACTIVE"

  admin_create_user_config {
    allow_admin_create_user_only = true
  }

  password_policy {
    minimum_length                   = 16
    require_lowercase                = true
    require_uppercase                = true
    require_numbers                  = true
    require_symbols                  = false
    temporary_password_validity_days = 1
  }

  schema {
    name                = "name"
    attribute_data_type = "String"
    mutable             = true
    required            = false

    string_attribute_constraints {
      min_length = 1
      max_length = 64
    }
  }
}

# The site's server signs trainees in with their password (USER_PASSWORD_AUTH) and keeps the ID
# token in an httpOnly cookie, so the client needs no secret and no hosted sign-in page.
resource "aws_cognito_user_pool_client" "site" {
  name         = "training-site"
  user_pool_id = aws_cognito_user_pool.trainees.id

  generate_secret               = false
  explicit_auth_flows           = ["ALLOW_USER_PASSWORD_AUTH", "ALLOW_REFRESH_TOKEN_AUTH"]
  prevent_user_existence_errors = "ENABLED"

  id_token_validity      = 12
  access_token_validity  = 12
  refresh_token_validity = 1
  token_validity_units {
    id_token      = "hours"
    access_token  = "hours"
    refresh_token = "days"
  }
}

resource "random_password" "trainee" {
  for_each = var.trainees

  length      = 20
  min_upper   = 2
  min_lower   = 2
  min_numeric = 2
  special     = false
}

resource "aws_cognito_user" "trainee" {
  for_each = var.trainees

  user_pool_id   = aws_cognito_user_pool.trainees.id
  username       = each.key
  password       = random_password.trainee[each.key].result
  message_action = "SUPPRESS"

  attributes = {
    name = each.value
  }
}
