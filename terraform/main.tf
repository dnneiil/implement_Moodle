# TODO: orquestração dos módulos networking, database e compute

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

module "compute" {
  # TODO: módulo de compute (EC2) que hospeda o Moodle via Docker Compose
  source = "./modules/compute"

  project_name     = var.project_name
  public_subnet_id = module.networking.public_subnet_ids[0]
  sg_app_id        = module.networking.sg_app_id
  key_name         = var.key_name

  db_host     = module.database.db_host
  db_port     = module.database.db_port
  db_name     = module.database.db_name
  db_username = module.database.db_username
  db_password = module.database.db_password

  repo_url    = var.repo_url
  repo_branch = var.repo_branch
}
