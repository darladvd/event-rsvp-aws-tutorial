# Looks up your account's default VPC so we can attach a database security group without creating custom networking.
data "aws_vpc" "default" {
  default = true
}

# Generates a random 16-character alphanumeric password for the MySQL admin user so no secret is hardcoded in Git.
resource "random_password" "db_password" {
  length  = 16
  special = false
}

# Creates a firewall security group allowing MySQL traffic on port 3306 for Lambda and local SQL seeding.
resource "aws_security_group" "rds" {
  name        = "${var.project_name}-rds-sg"
  description = "Allows MySQL (TCP 3306) access for Lambda and local database setup"
  vpc_id      = data.aws_vpc.default.id

  ingress {
    description = "MySQL access on port 3306"
    from_port   = 3306
    to_port     = 3306
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Project = var.project_name
    Managed = "terraform"
  }
}

# Provisions a Free-Tier eligible MySQL 8.0 database instance to store static event details.
resource "aws_db_instance" "events" {
  identifier              = "${var.project_name}-mysql"
  engine                  = "mysql"
  engine_version          = "8.0"
  instance_class          = "db.t3.micro"
  allocated_storage       = 20
  storage_type            = "gp2"
  storage_encrypted       = true
  db_name                 = "events_db"
  username                = "admin"
  password                = random_password.db_password.result
  vpc_security_group_ids  = [aws_security_group.rds.id]
  publicly_accessible     = true
  skip_final_snapshot     = true
  backup_retention_period = 0

  tags = {
    Project = var.project_name
    Managed = "terraform"
  }
}

