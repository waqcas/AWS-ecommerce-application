resource "aws_ecr_repository" "product_service" {
  name                 = "ecommerce/product-service" 
  image_tag_mutability = "MUTABLE"             

  force_delete = true

  tags = {
    Name = "ecommerce/product-service"
  }
}

resource "aws_ecr_repository" "cart_service" {
  name                 = "ecommerce/cart-service" 
  image_tag_mutability = "MUTABLE"             

  force_delete = true

  tags = {
    Name = "ecommerce/cart-service"
  }
}

resource "aws_ecr_repository" "user_service" {
  name                 = "ecommerce/user-service" 
  image_tag_mutability = "MUTABLE"             

  force_delete = true

  tags = {
    Name = "ecommerce/user-service"
  }
}

resource "aws_ecr_repository" "order_service" {
  name                 = "ecommerce/order-service" 
  image_tag_mutability = "MUTABLE"             

  force_delete = true

  tags = {
    Name = "ecommerce/order-service"
  }
}

resource "terraform_data" "push_service_containers" {

  triggers_replace = {
    always_run = timestamp()
  }

  provisioner "local-exec" {
    command = "bash ${path.module}/application-code/data/push_containers.sh ${var.region}"
  }

  depends_on = [
    terraform_data.build_service_containers
  ]

}

resource "terraform_data" "build_service_containers" {

  triggers_replace = {
    always_run = timestamp()
  }

  provisioner "local-exec" {
    command = "bash ${path.module}/application-code/data/build_containers.sh ${var.region}"
  }
}



