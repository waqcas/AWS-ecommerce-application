resource "aws_security_group" "rds_sg" {
  name        = "ecommerce-rds-sg"
  description = "ecommerce-rds-sg"
  vpc_id      = aws_vpc.my-vpc.id

  ingress {
    description = "PostgreSQL"
    from_port   = 5432
    to_port     = 5432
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
    Name = "rds-security-group"
  }
}


resource "aws_db_subnet_group" "db_subnet" {
  name       = "ecommerce-app-db-subnet-group"
  subnet_ids = [aws_subnet.database-ecs[0].id, aws_subnet.database-ecs[1].id]
  tags = {
    Name = "ecommerce-app-db-subnet-group"
  }
}


resource "aws_db_instance" "ecommerce_rds" {
  allocated_storage      = 20              
  db_name                = "ecommercedb"
  identifier             = "ecommerce-db"
  engine                 = "postgres"     
  availability_zone      =  var.az_zones[0]  
  engine_version         = "18.3"           
  instance_class         = "db.t3.micro"
  username               = "postgres"     
  password               = var.password
  storage_encrypted      = false
  performance_insights_enabled = false
  publicly_accessible = false
  backup_retention_period = 0
  monitoring_interval = 0
    
  vpc_security_group_ids = [aws_security_group.rds_sg.id]
  db_subnet_group_name   = aws_db_subnet_group.db_subnet.name
                           
  # Parameter group family must match the major version
  parameter_group_name   = aws_db_parameter_group.main.name 
  
  skip_final_snapshot    = true
}

resource "aws_db_parameter_group" "main" {
  name   = "db-parameter-group"
  family = "postgres18"

  parameter {
    name  = "log_connections"
    value = "all"
  }

  parameter {
    name  = "log_disconnections"
    value = "1"
  }

  parameter {
    name  = "log_duration"
    value = "1"
  }

}


# aws rds describe-db-engine-versions \
#     --region ap-south-1 \
#     --engine postgres \
#     --query "DBEngineVersions[].{Engine:Engine,Version:EngineVersion}" \
#     --output table
