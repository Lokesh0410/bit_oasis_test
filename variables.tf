variable "public_subnet_cidrs" {
  type        = list(string)
  description = "Public Subnet CIDR values"
  default     = ["192.168.1.0/24", "192.168.2.0/24"]
}

variable "private_subnet_cidrs" {
  type        = list(string)
  description = "Private Subnet CIDR values"
  default     = ["192.168.3.0/24", "192.168.4.0/24"]
}

variable "db_username" {
  description = "RDS root username"
  default     = "someusername"
}

variable "db_password" {
  description = "RDS root user password"
  sensitive   = true
}