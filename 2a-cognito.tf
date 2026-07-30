resource "aws_cognito_user_pool" "this" {
  name = "ecommerce-application-user-pool-1"

  username_attributes      = ["email"]
  auto_verified_attributes = ["email"]

  # Self-registration
  admin_create_user_config {
    allow_admin_create_user_only = false
  }

  # Required attributes
  schema {
    name                = "email"
    attribute_data_type = "String"
    required            = true
    mutable             = true
  }

  schema {
    name                = "name"
    attribute_data_type = "String"
    required            = true
    mutable             = true
  }


}


resource "aws_cognito_user_pool_client" "client" {
  name            = "ecommerce-application-user-pool-client"
  user_pool_id    = aws_cognito_user_pool.this.id
  generate_secret = false

  allowed_oauth_flows_user_pool_client = true
  allowed_oauth_flows = ["code"]
  allowed_oauth_scopes = ["openid", "email", "phone"]

  # Authentication flows
  explicit_auth_flows = [
    "ALLOW_USER_PASSWORD_AUTH",
    "ALLOW_USER_SRP_AUTH",
    "ALLOW_REFRESH_TOKEN_AUTH"
  ]

  supported_identity_providers = ["COGNITO"]

  callback_urls = [   
    "https://${aws_cloudfront_distribution.cdn.domain_name}"
  ]
}

resource "aws_cognito_user_pool_domain" "ecomm" {
  domain       = "ecom" 
  user_pool_id = aws_cognito_user_pool.this.id
}


# output "user_pool_id" {
#   description = "Cognito User Pool ID"
#   value       = aws_cognito_user_pool.this.id
# }

# output "user_pool_client_id" {
#   description = "User Pool Client ID"
#   value       = aws_cognito_user_pool_client.client.id
# }

# output "cognito_domain" {
#   description = "Cognito Domain URL"
#   value       = "https://${aws_cognito_user_pool_domain.ecomm.domain}.auth.${var.region}.amazoncognito.com"
# }
