resource "aws_ecs_cluster" "ecs_cluster_fargate" {
  name = "ecommerce-app-cluster"
}


resource "aws_ecs_cluster_capacity_providers" "fargate_providers" {
  cluster_name = aws_ecs_cluster.ecs_cluster_fargate.name

  capacity_providers = ["FARGATE", "FARGATE_SPOT"]
}

resource "aws_ecs_service" "service-product-service" {
  name            = "product-service-service"
  cluster         = aws_ecs_cluster.ecs_cluster_fargate.id
  task_definition = aws_ecs_task_definition.product-service.arn
  desired_count   = 1 

  availability_zone_rebalancing = "ENABLED"

  capacity_provider_strategy {
    capacity_provider = "FARGATE"
    base              = 0   # At least 1 task runs on standard Fargate
    weight            = 1   # Ratio part for Fargate overflow
  }

#   capacity_provider_strategy {
#     capacity_provider = "FARGATE_SPOT"
#     weight            = 3   # 3x more overflow tasks go to Fargate Spot
#   }

  network_configuration {
    subnets          = [aws_subnet.private-ecs[0].id, aws_subnet.private-ecs[1].id]
    security_groups  = [aws_security_group.ecs_sg.id] 
    assign_public_ip = false
  }

  # ⚖️ Load Balancer integration block
  load_balancer {
    target_group_arn = aws_lb_target_group.product-tg.arn
    container_name   = "product-service"  # Must exactly match the name in your task definition
    container_port   = 8001       
  }
}


resource "aws_ecs_service" "service-cart-service" {
  name            = "cart-service-service"
  cluster         = aws_ecs_cluster.ecs_cluster_fargate.id
  task_definition = aws_ecs_task_definition.cart-service.arn 
  desired_count   = 1 

  availability_zone_rebalancing = "ENABLED"

  capacity_provider_strategy {
    capacity_provider = "FARGATE"
    base              = 0   # At least 1 task runs on standard Fargate
    weight            = 1   # Ratio part for Fargate overflow
  }

  network_configuration {
    subnets          = [aws_subnet.private-ecs[0].id, aws_subnet.private-ecs[1].id]
    security_groups  = [aws_security_group.ecs_sg.id] 
    assign_public_ip = false
  }

  # ⚖️ Load Balancer integration block
  load_balancer {
    target_group_arn = aws_lb_target_group.cart-tg.arn  
    container_name   = "cart-service"  # Must exactly match the name in your task definition
    container_port   = 8002       
  }
}

# user-service
resource "aws_ecs_service" "service-user-service" {
  name            = "user-service-service"
  cluster         = aws_ecs_cluster.ecs_cluster_fargate.id
  task_definition = aws_ecs_task_definition.user-service.arn
  desired_count   = 1 

  availability_zone_rebalancing = "ENABLED"

  capacity_provider_strategy {
    capacity_provider = "FARGATE"
    base              = 0   # At least 1 task runs on standard Fargate
    weight            = 1   # Ratio part for Fargate overflow
  }

  network_configuration {
    subnets          = [aws_subnet.private-ecs[0].id, aws_subnet.private-ecs[1].id]
    security_groups  = [aws_security_group.ecs_sg.id] 
    assign_public_ip = false
  }

  # ⚖️ Load Balancer integration block
  load_balancer {
    target_group_arn = aws_lb_target_group.user-tg.arn
    container_name   = "user-service"  # Must exactly match the name in your task definition
    container_port   = 8003      
  }
}


# order-service
resource "aws_ecs_service" "service-order-service" {
  name            = "order-service-service"
  cluster         = aws_ecs_cluster.ecs_cluster_fargate.id
  task_definition = aws_ecs_task_definition.order-service.arn
  desired_count   = 1 

  availability_zone_rebalancing = "ENABLED"

  capacity_provider_strategy {
    capacity_provider = "FARGATE"
    base              = 0   # At least 1 task runs on standard Fargate
    weight            = 1   # Ratio part for Fargate overflow
  }

  network_configuration {
    subnets          = [aws_subnet.private-ecs[0].id, aws_subnet.private-ecs[1].id]
    security_groups  = [aws_security_group.ecs_sg.id] 
    assign_public_ip = false
  }

  # ⚖️ Load Balancer integration block
  load_balancer {
    target_group_arn = aws_lb_target_group.order-tg.arn
    container_name   = "order-service"  # Must exactly match the name in your task definition
    container_port   = 8004      
  }
}





