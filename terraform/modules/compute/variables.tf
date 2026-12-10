# TODO: variáveis do módulo compute (EC2)

variable "project_name" {
  description = "Nome do projeto, usado como prefixo nos recursos"
  type        = string
}

variable "public_subnet_id" {
  description = "ID da subnet pública onde a EC2 será lançada"
  type        = string
}

variable "sg_app_id" {
  description = "ID do security group da aplicação"
  type        = string
}

variable "key_name" {
  description = "Nome do key pair para acesso SSH (opcional)"
  type        = string
  default     = null
}

variable "db_host" {
  description = "Endpoint do banco de dados RDS"
  type        = string
}

variable "db_port" {
  description = "Porta do banco de dados RDS"
  type        = number
}

variable "db_name" {
  description = "Nome do banco de dados"
  type        = string
}

variable "db_username" {
  description = "Usuário master do banco de dados"
  type        = string
}

variable "db_password" {
  description = "Senha master do banco de dados"
  type        = string
  sensitive   = true
}

variable "repo_url" {
  description = "URL do repositório Git com o código da aplicação"
  type        = string
}

variable "repo_branch" {
  description = "Branch do repositório a ser clonado"
  type        = string
}
