# Design — networking

## Estrutura de arquivos

```
terraform/modules/networking/
  main.tf       # VPC, subnets, IGW, route table, security groups
  variables.tf  # project_name, vpc_cidr, ssh_allowed_cidr
  outputs.tf    # vpc_id, subnet ids, sg ids
```

## Recursos AWS (em main.tf)

| Recurso | Terraform ID | Notas |
|---|---|---|
| `aws_vpc` | `main` | CIDR `var.vpc_cidr`, DNS habilitado |
| `aws_subnet` | `public[0..1]` | CIDRs `10.0.1.0/24`, `10.0.2.0/24` |
| `aws_subnet` | `private[0..1]` | CIDRs `10.0.11.0/24`, `10.0.12.0/24` |
| `aws_internet_gateway` | `main` | Anexado à VPC |
| `aws_route_table` | `public` | Rota `0.0.0.0/0 → IGW` |
| `aws_route_table_association` | `public[0..1]` | Associa RT às subnets públicas |
| `aws_security_group` | `app` | sg-app |
| `aws_security_group` | `db` | sg-db; origem restrita ao sg-app |

## Decisões

- Subnets declaradas via `count = 2` com listas de CIDRs e AZs.
- `sg-db` referencia `aws_security_group.app.id` como `source_security_group_id` — sem CIDR externo.
- Nomes de recursos usam `var.project_name` como prefixo para identificação.

## Justificativas (ajuste manual)

- **2 subnets públicas em AZs diferentes:** exigência da prova e base para alta disponibilidade futura (ex.: um load balancer exige 2 AZs).
- **2 subnets privadas em AZs diferentes:** o DB Subnet Group do RDS exige subnets em pelo menos 2 AZs.
- **RDS em subnet privada:** a route table privada não tem rota para o Internet Gateway, então o banco não é alcançável pela internet.
- **sg-db referenciando o sg-app (e não um CIDR):** só instâncias que usam o sg-app chegam na porta 5432; se o IP da EC2 mudar, a regra continua válida.
- **SSH restrito a var.ssh_allowed_cidr:** reduz a superfície de ataque; a porta 22 nunca fica aberta para 0.0.0.0/0.
- **Security Groups são stateful:** a resposta de uma conexão permitida volta automaticamente, sem regra de saída específica.
