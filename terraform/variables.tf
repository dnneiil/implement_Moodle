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

variable "key_name" {
  description = "Nome do key pair EC2 para acesso SSH (opcional)"
  type        = string
  default     = null
}

variable "repo_url" {
  description = "URL do repositório Git com o código da aplicação"
  type        = string
  default     = "https://github.com/dnneiil/implement_Moodle.git"
}

variable "repo_branch" {
  description = "Branch do repositório a ser clonado"
  type        = string
  default     = "main"
}
