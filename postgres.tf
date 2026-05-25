
# Can also use official module for RDS if we are not restricted with Free tier :
# https://registry.terraform.io/modules/terraform-aws-modules/rds/aws/latest/examples/complete-postgres?tab=outputs

resource "aws_db_instance" "postgresql" {
  identifier             = "novacert-postgres"
  engine                 = "postgres"
  instance_class         = "db.t3.micro"
  allocated_storage      = 20
  db_name                = "Novacertdb"
  username               = var.db_username
  password               = var.db_password
  db_subnet_group_name   = aws_db_subnet_group.novacert_subnet_group.name
  vpc_security_group_ids = [aws_security_group.rds_sg.id]
  publicly_accessible    = false
  skip_final_snapshot    = true
}

resource "aws_db_subnet_group" "novacert_subnet_group" {
  name       = "novacert_subnet_group"
  subnet_ids = aws_subnet.private_subnets[*].id
}

