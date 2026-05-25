module "alb" {
  source  = "terraform-aws-modules/alb/aws"
  version = "~> 9.0"

  name    = "novacert-alb"
  vpc_id  = aws_vpc.main.id
  subnets = aws_subnet.public_subnets[*].id

  security_groups = [aws_security_group.alb_sg.id]

  listeners = {
    http = {
      port     = 80
      protocol = "HTTP"
      forward = {
        target_group_key = "nginx"
      }
    }
  }

  target_groups = {
    nginx = {
      name              = "novacert-target-group"
      backend_protocol  = "HTTP"
      backend_port      = 80
      target_type       = "instance"
      vpc_id            = aws_vpc.main.id
      create_attachment = false

      health_check = {
        enabled             = true
        path                = "/"
        port                = "traffic-port"
        protocol            = "HTTP"
        healthy_threshold   = 3
        unhealthy_threshold = 3
        timeout             = 6
        interval            = 15
        matcher             = "200"
      }
    }
  }

  tags = {
    Name = "Novacert ALB"
  }
}
