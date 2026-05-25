data "aws_ami" "amazon_linux_2023" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }
}

resource "aws_launch_template" "nginx_lt" {
  name_prefix   = "novacert-nginx-"
  image_id      = data.aws_ami.amazon_linux_2023.id
  instance_type = "t3.micro"

  vpc_security_group_ids = [aws_security_group.ec2_sg.id]

  user_data = base64encode(<<EOF
#!/bin/bash
dnf update -y
dnf install -y nginx
systemctl start nginx
systemctl enable nginx
EOF
  )

  tag_specifications {
    resource_type = "instance"
    tags = {
      Name = "Novacert Nginx Instance"
    }
  }
}

resource "aws_autoscaling_group" "nginx_asg" {
  name                = "novacert-nginx-asg"
  vpc_zone_identifier = aws_subnet.private_subnets[*].id
  min_size            = 1
  max_size            = 3
  desired_capacity    = 1
  target_group_arns   = [module.alb.target_groups["nginx"].arn]

  launch_template {
    id      = aws_launch_template.nginx_lt.id
    version = "$Latest"
  }

  tag {
    key                 = "Name"
    value               = "Novacert ASG Worker"
    propagate_at_launch = true
  }
}
