# TODO: ajustar descrições conforme necessidade do projeto

variable "project_name" {
  type        = string
  description = "Prefixo para nomes dos recursos"
}

variable "vpc_cidr" {
  type        = string
  description = "CIDR block da VPC"
}

variable "ssh_allowed_cidr" {
  type        = string
  description = "CIDR autorizado para SSH"
}
