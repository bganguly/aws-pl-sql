output "db_endpoint" {
  description = "RDS Oracle endpoint"
  value       = aws_db_instance.oracle.address
}

output "db_port" {
  description = "RDS Oracle listener port"
  value       = aws_db_instance.oracle.port
}

output "db_name" {
  description = "Oracle service/database name"
  value       = var.db_name
}

output "db_username" {
  description = "Oracle master username"
  value       = var.db_username
}

output "db_password" {
  description = "Oracle master password"
  value       = random_password.db_password.result
  sensitive   = true
}
