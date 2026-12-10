# Tasks — networking

- [x] 1. Criar `terraform/modules/networking/variables.tf` com `project_name`, `vpc_cidr`, `ssh_allowed_cidr` (sem default).
- [x] 2. Criar `terraform/modules/networking/main.tf` com VPC, 4 subnets, IGW, route table pública + associações, sg-app e sg-db.
- [x] 3. Criar `terraform/modules/networking/outputs.tf` com `vpc_id`, `public_subnet_ids`, `private_subnet_ids`, `sg_app_id`, `sg_db_id`.
