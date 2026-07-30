resource "aws_security_group" "ecs_sg" {
  name        = "ecommerce-ecs-task-sg"
  description = "ecommerce-ecs-task-sg"
  vpc_id      = aws_vpc.my-vpc.id

  ingress {
    description = "product-service"
    from_port   = 8001
    to_port     = 8001
    protocol    = "tcp"
    security_groups = [aws_security_group.alb_sg.id]
  }

  ingress {
    description = "cart-service"
    from_port   = 8002
    to_port     = 8002
    protocol    = "tcp"
    security_groups = [aws_security_group.alb_sg.id]
  }

  ingress {
    description = "user-service"
    from_port   = 8003
    to_port     = 8003
    protocol    = "tcp"
    security_groups = [aws_security_group.alb_sg.id]
  }

  ingress {
    description = "order-service"
    from_port   = 8004
    to_port     = 8004
    protocol    = "tcp"
    security_groups = [aws_security_group.alb_sg.id]
  }

  egress {
    description = "Allow all outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

data "aws_caller_identity" "current" {}

#################### ecs_role #####################
resource "aws_iam_role" "ecs_role" {
  name = "ecs_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Sid    = ""
        Principal = {
          Service = "ecs-tasks.amazonaws.com"
        }
      },
    ]
  })
}

resource "aws_iam_role_policy_attachment" "dynamodb" {
  role       = aws_iam_role.ecs_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonDynamoDBFullAccess_v2"
}

resource "aws_iam_role_policy_attachment" "s3readonly" {
  role       = aws_iam_role.ecs_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonS3ReadOnlyAccess"
}

resource "aws_iam_role_policy_attachment" "snsfullaccess" {
  role       = aws_iam_role.ecs_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSNSFullAccess"
}               

resource "aws_iam_role_policy_attachment" "ssmreadonly" {
  role       = aws_iam_role.ecs_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMReadOnlyAccess"
}

resource "aws_iam_role_policy_attachment" "cloudwatchfullaccess" {
  role       = aws_iam_role.ecs_role.name
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchLogsFullAccess"
} 
######################################################################

#################### ecs_task_execution_role #####################
resource "aws_iam_role" "ecs_task_execution_role" {
  name = "ecs_task_execution_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Sid    = ""
        Principal = {
          Service = "ecs-tasks.amazonaws.com"
        }
      },
    ]
  })
}

resource "aws_iam_role_policy_attachment" "task_execution" {
  role       = aws_iam_role.ecs_task_execution_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

resource "aws_iam_role_policy_attachment" "task_execution_cloud_watch" {
  role       = aws_iam_role.ecs_task_execution_role.name
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchLogsFullAccess"
}


####################################################

resource "aws_ecs_task_definition" "product-service" {

  family = "product-service"
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu    = "256" # 0.25 vCPU 
  memory = "512" # 0.5 GB resource 
  task_role_arn      = aws_iam_role.ecs_role.arn
  execution_role_arn = aws_iam_role.ecs_task_execution_role.arn
                       
  container_definitions = jsonencode([
    {
      name      = "product-service"
      image     = "${data.aws_caller_identity.current.account_id}.dkr.ecr.${var.region}.amazonaws.com/ecommerce/product-service:latest"
      essential = true
      portMappings = [
        {
          containerPort = 8001
          hostPort      = 8001
          protocol      = "TCP"
          name          = "product-service-8001-tcp"
          appProtocol   = "http"
        }
      ]
      
      environment = [
        {
          name  = "ENVIRONMENT"
          value = "dev"
        },
        {
          name  = "AWS_REGION"
          value = "ap-south-1"
        }
      ]

      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = "/ecommerce/product-service"
          "awslogs-region"        = var.region
          "awslogs-stream-prefix" = "ecommerce"     
          "awslogs-create-group"  = "true"
        }
      }

    }
    ])

  runtime_platform {
    operating_system_family = "LINUX"
    cpu_architecture        = "X86_64"
  }

}

resource "aws_ecs_task_definition" "cart-service" {

  family = "cart-service"
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu    = "256" # 0.25 vCPU 
  memory = "512" # 0.5 GB resource 
  task_role_arn      = aws_iam_role.ecs_role.arn
  execution_role_arn = aws_iam_role.ecs_task_execution_role.arn
                       
  container_definitions = jsonencode([
    {
      name      = "cart-service"
      image     = "${data.aws_caller_identity.current.account_id}.dkr.ecr.${var.region}.amazonaws.com/ecommerce/cart-service:latest"
      essential = true
      portMappings = [
        {
          containerPort = 8002
          hostPort      = 8002
          protocol      = "TCP"
          name          = "cart-service-8002-tcp"
          appProtocol   = "http"
        }
      ]
      
      environment = [
        {
          name  = "ENVIRONMENT"
          value = "dev"
        },
        {
          name  = "AWS_REGION"
          value = "ap-south-1"
        }
      ]

      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = "/ecommerce/cart-service"
          "awslogs-region"        = var.region
          "awslogs-stream-prefix" = "ecommerce"     
          "awslogs-create-group"  = "true"
        }
      }

    }
    ])

  runtime_platform {
    operating_system_family = "LINUX"
    cpu_architecture        = "X86_64"
  }

}


resource "aws_ecs_task_definition" "user-service" {

  family = "user-service"
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu    = "256" # 0.25 vCPU 
  memory = "512" # 0.5 GB resource 
  task_role_arn      = aws_iam_role.ecs_role.arn
  execution_role_arn = aws_iam_role.ecs_task_execution_role.arn
                       
  container_definitions = jsonencode([
    {
      name      = "user-service"
      image     = "${data.aws_caller_identity.current.account_id}.dkr.ecr.${var.region}.amazonaws.com/ecommerce/user-service:latest"
      essential = true
      portMappings = [
        {
          containerPort = 8003
          hostPort      = 8003
          protocol      = "TCP"
          name          = "user-service-8003-tcp"
          appProtocol   = "http"
        }
      ]
      
      environment = [
        {
          name  = "ENVIRONMENT"
          value = "dev"
        },
        {
          name  = "AWS_REGION"
          value = "ap-south-1"
        }
      ]

      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = "/ecommerce/user-service"
          "awslogs-region"        = var.region
          "awslogs-stream-prefix" = "ecommerce"     
          "awslogs-create-group"  = "true"
        }
      }

    }
    ])

  runtime_platform {
    operating_system_family = "LINUX"
    cpu_architecture        = "X86_64"
  }

}

resource "aws_ecs_task_definition" "order-service" {

  family = "order-service"
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu    = "256" # 0.25 vCPU 
  memory = "512" # 0.5 GB resource 
  task_role_arn      = aws_iam_role.ecs_role.arn
  execution_role_arn = aws_iam_role.ecs_task_execution_role.arn
                       
  container_definitions = jsonencode([
    {
      name      = "order-service"
      image     = "${data.aws_caller_identity.current.account_id}.dkr.ecr.${var.region}.amazonaws.com/ecommerce/order-service:latest"
      essential = true
      portMappings = [
        {
          containerPort = 8004
          hostPort      = 8004
          protocol      = "TCP"
          name          = "order-service-8004-tcp"
          appProtocol   = "http"
        }
      ]
      
      environment = [
        {
          name  = "ENVIRONMENT"
          value = "dev"
        },
        {
          name  = "AWS_REGION"
          value = "ap-south-1"
        }
      ]

      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = "/ecommerce/order-service"
          "awslogs-region"        = var.region
          "awslogs-stream-prefix" = "ecommerce"     
          "awslogs-create-group"  = "true"
        }
      }

    }
    ])

  runtime_platform {
    operating_system_family = "LINUX"
    cpu_architecture        = "X86_64"
  }

  depends_on = [
    aws_ssm_parameter.sns_parameter
  ]

}
 