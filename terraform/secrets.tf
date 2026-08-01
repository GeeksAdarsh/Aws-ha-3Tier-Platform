resource "random_password" "db" {
  length           = 24
  special          = true
  override_special = "!#$%&*()-_=+[]{}"
}

resource "aws_secretsmanager_secret" "db" {
  name                    = "${var.name_prefix}/rds/credentials"
  description             = "RDS master credentials for the HA 3-tier app"
  recovery_window_in_days = 0 # lab: allow immediate recreate; raise in real envs

  tags = { Name = "${var.name_prefix}-db-secret" }
}

resource "aws_secretsmanager_secret_version" "db" {
  secret_id = aws_secretsmanager_secret.db.id

  secret_string = jsonencode({
    engine   = "mysql"
    host     = aws_db_instance.app.address
    port     = aws_db_instance.app.port
    dbname   = var.db_name
    username = var.db_username
    password = random_password.db.result
  })
}
