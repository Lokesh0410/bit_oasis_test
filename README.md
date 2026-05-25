# AWS Infrastructure Assessment

this repo contains the tf files for the infrastructure task. The setup uses a standard VPC with public and private subnets spanning multiple AZs. The database is a postgres rds instance sitting in the private subnets. For compute we have an auto-scaling group running Nginx instances that sit behind an ALB. I used the official terraform module for the ALB to keep things clean.

to deploy it, just run:
terraform init
terraform plan
terraform apply
(note: it will ask for the db password for the rds instance when you run apply)
And need to setup awscli to use access & secret key that was provided.

---
### Part 3 Notes on System Design

looking at the current architecture, there are a few single points of failure:
- we only have one NAT Gateway setup in one of the public subnets. if that AZ goes down, the instances in the other AZ won't be able to reach the internet, which means they can't install nginx on boot.
- the RDS database is just a single t3.micro instance right now. if that instance fails or the AZ goes down, the whole app drops until the database is recovered.
- the ASG is set to only run 1 instance by default. if that specific instance crashes, there will be downtime for a couple of minutes while the ASG notices and spins up a replacement.

To fix these issues and improve High Availability we could do a few things:
1. Multi-AZ: set up a NAT Gateway in every AZ so we aren't reliant on just one. Also turn on `multi_az = true` for the RDS instance so AWS automatically provisions a standby replica in a second AZ that it can failover to instantly.
2. Health Checks: change the ASG health check type to `ELB` instead of `EC2`. right now if nginx crashes but the server is running, the ASG thinks it's healthy. doing ELB health checks means the ASG will kill the instance if the app stops responding. we could also make the ALB hit a /health endpoint that actually queries the db to make sure the full stack is working.
3. Scaling: bump the desired capacity to at least 2 so we have redundancy from the start. Then add target tracking scaling policies so if the cpu usage hits like 60%, the ASG automatically scales out to handle traffic spikes before everything crashes.
