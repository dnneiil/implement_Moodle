# TODO: outputs da raiz do projeto

output "vpc_id" {
  description = "ID da VPC criada"
  value       = module.networking.vpc_id
}

output "db_host" {
  description = "Endpoint do banco de dados RDS"
  value       = module.database.db_host
}

output "public_ip" {
  description = "IP público da instância EC2"
  value       = module.compute.public_ip
}

output "public_dns" {
  description = "DNS público da instância EC2"
  value       = module.compute.public_dns
}

output "moodle_url" {
  description = "URL de acesso ao Moodle"
  value       = "http://${module.compute.public_dns}"
}
