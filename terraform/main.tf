# TODO: orquestração dos módulos networking e database

module "networking" {
  # TODO: módulo de rede (VPC, subnets, security groups)
  source = "./modules/networking"

  project_name     = var.project_name
  vpc_cidr         = var.vpc_cidr
  ssh_allowed_cidr = var.ssh_allowed_cidr
}

module "database" {
  # TODO: módulo do banco de dados RDS PostgreSQL
  source = "./modules/database"

  project_name       = var.project_name
  private_subnet_ids = module.networking.private_subnet_ids
  sg_db_id           = module.networking.sg_db_id
  db_name            = var.db_name
  db_username        = var.db_username
  db_password        = var.db_password
}
