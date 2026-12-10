# TODO: variáveis raiz do projeto

variable "project_name" {
  description = "Nome do projeto, usado como prefixo nos recursos"
  type        = string
  default     = "moodle"
}

variable "vpc_cidr" {
  description = "CIDR block da VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "ssh_allowed_cidr" {
  description = "CIDR permitido para acesso SSH à EC2"
  type        = string
}

variable "db_name" {
  description = "Nome do banco de dados"
  type        = string
  default     = "moodle"
}

variable "db_username" {
  description = "Usuário master do banco de dados"
  type        = string
  default     = "moodle"
}

variable "db_password" {
  description = "Senha master do banco de dados"
  type        = string
  sensitive   = true
}
