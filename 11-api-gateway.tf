# HTTP API
resource "aws_apigatewayv2_api" "http_api" {
  name          = "ecommerce-api-http-terraform"
  protocol_type = "HTTP"
  
  cors_configuration {
    allow_origins = ["*"]
    allow_methods = ["GET", "POST", "OPTIONS", "PUT", "DELETE"]
    # allow_headers = ["content-type", "authorization"]
    allow_headers = ["*"]
    # max_age       = 300
    max_age = 0
  }
}

resource "aws_apigatewayv2_stage" "dev" {
  api_id      = aws_apigatewayv2_api.http_api.id
  name        = "$default"
  auto_deploy = true
}

# Integration
resource "aws_apigatewayv2_integration" "api_integration" {
  api_id           = aws_apigatewayv2_api.http_api.id
  integration_type = "HTTP_PROXY"

  # Private Resource Connection Settings
  connection_type = "VPC_LINK"
  connection_id   = aws_apigatewayv2_vpc_link.vpc_link.id
                    
  integration_method = "ANY"
  integration_uri    = aws_lb_listener.internal_alb_listener.arn

}

# 3-Configure the Authorization
resource "aws_apigatewayv2_authorizer" "jwt_authorization" {
  api_id           = aws_apigatewayv2_api.http_api.id
  name             = "cognito-jwt-authorizer"
  authorizer_type  = "JWT"
  identity_sources = ["$request.header.Authorization"]

  jwt_configuration { 
    issuer   = "https://${aws_cognito_user_pool.this.endpoint}" # <-  endpoint 
    audience = [aws_cognito_user_pool_client.client.id] # <- app client id
  }
}

# 4 creating route
resource "aws_apigatewayv2_route" "products_route" {
  api_id    = aws_apigatewayv2_api.http_api.id
  route_key = "GET /products"
  
  # Integration
  target    = "integrations/${aws_apigatewayv2_integration.api_integration.id}"
                              
  # Enable authorization here
  # authorization_type = "JWT"
  # authorizer_id      = aws_apigatewayv2_authorizer.jwt_authorization.id
  

}

# 4 creating route
resource "aws_apigatewayv2_route" "proxy_route" {
  api_id    = aws_apigatewayv2_api.http_api.id
  route_key = "ANY /{proxy+}"
  
  # Integration
  target    = "integrations/${aws_apigatewayv2_integration.api_integration.id}"
                              
  #Enable authorization here
  authorization_type = "JWT"
  authorizer_id      = aws_apigatewayv2_authorizer.jwt_authorization.id
}

# 5 CORS route
resource "aws_apigatewayv2_route" "cors_route" {
  api_id    = aws_apigatewayv2_api.http_api.id
  route_key = "OPTIONS /{proxy+}"
  
  # Integration
  target    = "integrations/${aws_apigatewayv2_integration.api_integration.id}"
                              
  #Enable authorization here
  #authorization_type = "JWT"
  #authorizer_id      = aws_apigatewayv2_authorizer.jwt_authorization.id

}

