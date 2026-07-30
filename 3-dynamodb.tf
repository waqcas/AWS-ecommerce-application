resource "aws_dynamodb_table" "ecommerce_products" {
  name         = "ecommerce-products"
  billing_mode   = "PAY_PER_REQUEST"
  hash_key     = "product_id"              

  attribute {
    name = "product_id"
    type = "S" # S = String
  }
 
}

locals {
  product_data = jsondecode(file("${path.module}/application-code/data/products.json"))
}

resource "aws_dynamodb_table_item" "ecommerce_products_items" {
  for_each = { for item in local.product_data : item.product_id => item }

  table_name = aws_dynamodb_table.ecommerce_products.name
  hash_key   = aws_dynamodb_table.ecommerce_products.hash_key

  item = jsonencode({
    product_id = { S = each.value.product_id }
    name       = { S = each.value.name }
    description = { S = each.value.description }
    category = { S = each.value.category }
    price      = { N = tostring(each.value.price) }
    stock = { N = tostring(each.value.stock) }
    # image_url = { S = replace(each.value.image_url, "/^[^\\/]+/", "https://${data.aws_cloudfront_distribution.distribution.domain_name}")}                  
    image_url = { S = replace(each.value.image_url, "/^[^\\/]+/", "https://${aws_cloudfront_distribution.cdn.domain_name}")}
  })                                                
  
  depends_on = [
    aws_cloudfront_distribution.cdn
  ]
}        

resource "aws_dynamodb_table" "ecommerce_cart" {
  name         = "ecommerce-cart"
  billing_mode   = "PAY_PER_REQUEST"
  hash_key     = "user_id"              

  attribute {
    name = "user_id"
    type = "S" # S = String
  }
 
}
