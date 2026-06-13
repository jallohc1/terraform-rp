#DB Subnet Group
resource "aws_db_subnet_group" "rp" {
  name        = "rp-db-subnet-group"
  description = "Private subnets for resume portal RDS"
  subnet_ids  = [aws_subnet.private1.id, aws_subnet.private2.id]

  tags = {
    Name    = "rp-db-subnet-group"
    Project = "ResumePortal"
  }
}

#RDS PostgreSQL Database
resource "aws_db_instance" "rp" {
  identifier     = "rp-db"
  engine         = "postgres"
  engine_version = "17"
  instance_class = "db.t3.micro"

  allocated_storage     = 20
  storage_type          = "gp3"
  max_allocated_storage = 0

  db_name  = "portal"
  username = "portaladmin"
  password = var.db_password

  db_subnet_group_name   = aws_db_subnet_group.rp.name
  vpc_security_group_ids = [aws_security_group.rds.id]
  port                   = 5432
  publicly_accessible    = false
  multi_az               = false

 

  backup_retention_period = 1

  storage_encrypted = true
  kms_key_id        = aws_kms_key.rds.arn

  deletion_protection = false
  skip_final_snapshot = true

  tags = {
    Name    = "rp-db"
    Project = "ResumePortal"
  }
}