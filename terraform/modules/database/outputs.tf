# TODO: outputs do módulo database

output "db_host" {
  description = "Endpoint (address) da instância RDS"
  value       = aws_db_instance.this.address
}

output "db_port" {
  description = "Porta da instância RDS"
  value       = aws_db_instance.this.port
}

output "db_name" {
  description = "Nome do banco de dados"
  value       = aws_db_instance.this.db_name
}

output "db_username" {
  description = "Usuário master do banco de dados"
  value       = aws_db_instance.this.username
}

output "db_password" {
  description = "Senha master do banco de dados"
  value       = aws_db_instance.this.password
  sensitive   = true
}
