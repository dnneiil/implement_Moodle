# Requirements — networking

## Functional

1. **VPC**: criar VPC com CIDR `10.0.0.0/16`, `enable_dns_hostnames = true`, `enable_dns_support = true`.

2. **Subnets públicas**: duas subnets com `map_public_ip_on_launch = true`.
   - `10.0.1.0/24` em `us-east-1a`
   - `10.0.2.0/24` em `us-east-1b`

3. **Subnets privadas**: duas subnets sem IP público automático.
   - `10.0.11.0/24` em `us-east-1a`
   - `10.0.12.0/24` em `us-east-1b`

4. **Internet Gateway**: um IGW anexado à VPC.

5. **Route table pública**: rota `0.0.0.0/0 → IGW`, associada às duas subnets públicas.

6. **sg-app**: security group para a aplicação.
   - Entrada: porta 80 de `0.0.0.0/0`; porta 22 de `var.ssh_allowed_cidr`
   - Saída: todo tráfego liberado

7. **sg-db**: security group para o banco de dados.
   - Entrada: porta 5432 somente com origem no `sg-app`
   - Sem entradas externas; saída liberada

## Variables

| Nome | Tipo | Default | Descrição |
|---|---|---|---|
| `project_name` | `string` | — | Prefixo para nomes dos recursos |
| `vpc_cidr` | `string` | — | CIDR block da VPC |
| `ssh_allowed_cidr` | `string` | — | CIDR autorizado para SSH |

## Outputs

| Nome | Descrição |
|---|---|
| `vpc_id` | ID da VPC |
| `public_subnet_ids` | Lista de IDs das subnets públicas |
| `private_subnet_ids` | Lista de IDs das subnets privadas |
| `sg_app_id` | ID do security group da aplicação |
| `sg_db_id` | ID do security group do banco |

## Constraints

- Terraform >= 1.5, provider AWS `~> 5.0`, região `us-east-1`.
- Proibido criar recursos IAM, Route53, ACM ou CloudFront.
- Todo arquivo `.tf` do módulo deve conter ao menos um comentário `# TODO:`.
