resource "aws_db_subnet_group" "app" {
  name       = "${var.name_prefix}-db"
  subnet_ids = aws_subnet.db[*].id
  tags       = { Name = "${var.name_prefix}-db-subnets" }
}

resource "aws_db_instance" "app" {
  identifier     = "${var.name_prefix}-mysql"
  engine         = "mysql"
  engine_version = "8.0"

  instance_class        = var.db_instance_class
  allocated_storage     = 20
  max_allocated_storage = 50
  storage_type          = "gp3"
  storage_encrypted     = true

  db_name  = var.db_name
  username = var.db_username
  password = random_password.db.result

  db_subnet_group_name   = aws_db_subnet_group.app.name
  vpc_security_group_ids = [aws_security_group.db.id]
  publicly_accessible    = false
  multi_az               = var.db_multi_az

  backup_retention_period = 7
  deletion_protection     = false # lab; turn on for anything you care about
  skip_final_snapshot     = true
  apply_immediately       = true

  tags = { Name = "${var.name_prefix}-mysql" }
}
