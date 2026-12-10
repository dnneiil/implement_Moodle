# TODO: outputs da raiz do projeto

output "vpc_id" {
  description = "ID da VPC criada"
  value       = module.networking.vpc_id
}

output "db_host" {
  description = "Endpoint do banco de dados RDS"
  value       = module.database.db_host
}
