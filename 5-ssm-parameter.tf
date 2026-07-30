resource "aws_ssm_parameter" "region" {
  name        = "/ecommerce/dev/aws/region"
  type        = "String" 
  value       = var.region
  tier        = "Standard"
}

resource "aws_ssm_parameter" "db_host" {
  name        = "/ecommerce/dev/db/host"
  type        = "String" 
  value       = aws_db_instance.ecommerce_rds.address
  tier        = "Standard"
  
  depends_on = [
    aws_db_instance.ecommerce_rds
  ]
}

resource "aws_ssm_parameter" "db_password" {
  name        = "/ecommerce/dev/db/password"
  type        = "SecureString" 
  value       = var.password
  tier        = "Standard"
}

resource "aws_ssm_parameter" "product_service" {
  name        = "/ecommerce/dev/product-service-url"
  type        = "String" 
  value       = "http://${aws_lb.internal_alb.dns_name}"
  tier        = "Standard"

  depends_on = [
    aws_lb.internal_alb
  ]
}

resource "aws_ssm_parameter" "cart_service" {
  name        = "/ecommerce/dev/cart-service-url"
  type        = "String" 
  value       = "http://${aws_lb.internal_alb.dns_name}"
  tier        = "Standard"

  depends_on = [
    aws_lb.internal_alb
  ]
}

resource "aws_ssm_parameter" "user_service" {
  name        = "/ecommerce/dev/user-service-url"
  type        = "String" 
  value       = "http://${aws_lb.internal_alb.dns_name}"
  tier        = "Standard"

  depends_on = [
    aws_lb.internal_alb
  ]
}

resource "aws_ssm_parameter" "order_service" {
  name        = "/ecommerce/dev/order-service-url"
  type        = "String" 
  value       = "http://${aws_lb.internal_alb.dns_name}"
  tier        = "Standard"
  depends_on = [
    aws_lb.internal_alb
  ]
}

# used in integration module
resource "aws_ssm_parameter" "sns_parameter" {
  name        = "/ecommerce/dev/sns/topic-arn"
  type        = "String" 
  value       = aws_sns_topic.standard_topic.arn
  tier        = "Standard"
  depends_on = [
    aws_sns_topic.standard_topic
  ]
}