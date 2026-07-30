resource "aws_security_group" "vpclink_sg" {
  name        = "ecommerce-api-vpc-link-sg"
  description = "ecommerce-api-vpc-link-sg"
  vpc_id      = aws_vpc.my-vpc.id

  ingress {
    description = "http"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "https"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Allow all outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_apigatewayv2_vpc_link" "vpc_link" {
  name               = "ecommerce-api-vpclink"
  security_group_ids = [aws_security_group.vpclink_sg.id]
  # subnet_ids         = data.aws_subnets.example.ids
  subnet_ids = aws_subnet.private-ecs[*].id

  tags = {
    Usage = "ecommerce_app"
  }
}

