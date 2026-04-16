variable "aws_region" {
  description = "AWS region to deploy into"
  type        = string
  default     = "us-east-1"
}

variable "name_prefix" {
  description = "Prefix for resource names"
  type        = string
  default     = "aws-plsql-demo"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC created for the demo"
  type        = string
  default     = "10.42.0.0/16"
}

variable "db_name" {
  description = "Initial Oracle DB name"
  type        = string
  default     = "ORCL"
}

variable "db_username" {
  description = "Master username for Oracle"
  type        = string
  default     = "admin"
}

variable "instance_class" {
  description = "RDS instance class"
  type        = string
  default     = "db.t3.medium"
}

variable "allocated_storage" {
  description = "RDS allocated storage in GB"
  type        = number
  default     = 20
}

variable "allowed_cidr" {
  description = "CIDR allowed to connect to Oracle listener on 1521"
  type        = string
  default     = "0.0.0.0/0"
}
