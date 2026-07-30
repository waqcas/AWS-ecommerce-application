resource "aws_security_group" "alb_sg" {
  name        = "ecommerce-alb-sg"
  description = "ecommerce-alb-sg"
  vpc_id      = aws_vpc.my-vpc.id

  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["10.10.0.0/16"]
  }

  egress {
    description = "Allow all outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "ecommerce-alb-sg"
  }
}

resource "aws_lb_target_group" "product-tg" {
  name     = "product-tg"
  port     = 8001
  protocol = "HTTP"
  vpc_id   = aws_vpc.my-vpc.id
  target_type = "ip"

  health_check {
    enabled             = true
    path                = "/health"
    port                = "traffic-port"
    protocol            = "HTTP"
    healthy_threshold   = 5
    unhealthy_threshold = 2
    timeout             = 5
    interval            = 30
    matcher             = "200"
  }

   deregistration_delay = 30 

  stickiness {
    type            = "lb_cookie"
    cookie_duration = 86400
    enabled         = true
  }

  tags = {
    Name = "product-target-group"
  }
}

resource "aws_lb_target_group" "cart-tg" {
  name     = "cart-tg"
  port     = 8002
  protocol = "HTTP"
  vpc_id   = aws_vpc.my-vpc.id
  target_type = "ip"

  health_check {
    enabled             = true
    path                = "/health"
    port                = "traffic-port"
    protocol            = "HTTP"
    healthy_threshold   = 5
    unhealthy_threshold = 2
    timeout             = 5
    interval            = 30
    matcher             = "200"
  }

   deregistration_delay = 30 

  stickiness {
    type            = "lb_cookie"
    cookie_duration = 86400
    enabled         = true
  }

  tags = {
    Name = "cart-target-group"
  }
}

resource "aws_lb_target_group" "user-tg" {
  name     = "user-tg"
  port     = 8003
  protocol = "HTTP"
  vpc_id   = aws_vpc.my-vpc.id
  target_type = "ip"

  health_check {
    enabled             = true
    path                = "/health"
    port                = "traffic-port"
    protocol            = "HTTP"
    healthy_threshold   = 5
    unhealthy_threshold = 2
    timeout             = 5
    interval            = 30
    matcher             = "200"
  }

   deregistration_delay = 30 

  stickiness {
    type            = "lb_cookie"
    cookie_duration = 86400
    enabled         = true
  }

  tags = {
    Name = "user-target-group"
  }
}

resource "aws_lb_target_group" "order-tg" {
  name     = "order-tg"
  port     = 8004
  protocol = "HTTP"
  vpc_id   = aws_vpc.my-vpc.id
  target_type = "ip"

  health_check {
    enabled             = true
    path                = "/health"
    port                = "traffic-port"
    protocol            = "HTTP"
    healthy_threshold   = 5
    unhealthy_threshold = 2
    timeout             = 5
    interval            = 30
    matcher             = "200"
  }

   deregistration_delay = 30 

  stickiness {
    type            = "lb_cookie"
    cookie_duration = 86400
    enabled         = true
  }

  tags = {
    Name = "order-target-group"
  }
}

resource "aws_lb" "internal_alb" {
  name               = "ecommerce-alb"
  internal           = true
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb_sg.id]  
  subnets = aws_subnet.private-ecs[*].id
  ip_address_type = "ipv4"

  
  tags = {
    Name = "ecommerce-alb"
  }
}

resource "aws_lb_listener" "internal_alb_listener" {
  load_balancer_arn = aws_lb.internal_alb.arn
  port              = "80"
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.product-tg.arn
  }
}

resource "aws_lb_listener_rule" "product-tg" {
  listener_arn = aws_lb_listener.internal_alb_listener.arn
  priority     = 1 

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.product-tg.arn
  }

  condition {
    path_pattern {
      values = ["/products*"]
    }
  }
}

resource "aws_lb_listener_rule" "cart-tg" {
  listener_arn = aws_lb_listener.internal_alb_listener.arn
  priority     = 2 

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.cart-tg.arn
  }

  condition {
    path_pattern {
      values = ["/cart*"]
    }
  }
}


resource "aws_lb_listener_rule" "user-tg" {
  listener_arn = aws_lb_listener.internal_alb_listener.arn
  priority     = 3

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.user-tg.arn
  }                    

  condition {
    path_pattern {
      values = ["/user*"]
    }
  }
}

resource "aws_lb_listener_rule" "order-tg" {
  listener_arn = aws_lb_listener.internal_alb_listener.arn
  priority     = 4

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.order-tg.arn
  }                                        

  condition {
    path_pattern {
      values = ["/order*"]
    }
  }
}

