# Design de Arquitetura

## Visão Geral

Esta infraestrutura provisiona o Moodle na AWS usando Terraform organizado em três módulos: `networking`, `compute` e `database`. O objetivo é hospedar a plataforma de aprendizado em uma instância EC2 pública conectada a um banco de dados RDS PostgreSQL 15 isolado em subnets privadas, dentro de uma VPC dedicada na região `us-east-1`.

O Moodle é executado via Docker Compose na instância EC2 (`t3.micro`, Amazon Linux 2023). O `user_data.sh` é responsável pelo provisionamento completo no boot: criação de swap de 2 GB, instalação de Docker e Docker Compose v2, clone do repositório, geração do `.env` com as credenciais do banco e inicialização dos containers com `docker compose -f docker-compose.aws.yml up -d --build`.

A EC2 se conecta ao RDS pelo endpoint privado na porta 5432. O tráfego externo chega pela internet, atravessa o Internet Gateway, alcança a EC2 na porta 80 e é encaminhado para o container Moodle. O banco de dados nunca é exposto à internet.

As decisões de alto nível priorizaram segurança (RDS sem acesso público, SSH restrito a um CIDR /32), compatibilidade com o AWS Academy Learner Lab (sem criação de recursos IAM, uso do `LabInstanceProfile` fixo) e custo mínimo viável para ambiente de estudo (instâncias `t3.micro` e `db.t3.micro`).

## Diagrama de Arquitetura

```
                        Internet
                            │
                            ▼
                   ┌─────────────────┐
                   │ Internet Gateway │
                   └────────┬────────┘
                            │
              ┌─────────────▼──────────────────────────────────────┐
              │  VPC  10.0.0.0/16  (us-east-1)                     │
              │                                                      │
              │  ┌─────────────────────────┐                        │
              │  │  Subnet pública 1a       │  10.0.1.0/24          │
              │  │  ┌───────────────────┐  │                        │
              │  │  │  EC2  t3.micro    │  │  sg-app                │
              │  │  │  Amazon Linux 2023│  │  ← :80  0.0.0.0/0     │
              │  │  │  Moodle (Docker)  │  │  ← :22  <meu-IP>/32   │
              │  │  └────────┬──────────┘  │                        │
              │  └───────────│─────────────┘                        │
              │              │                                       │
              │  ┌─────────────────────────┐                        │
              │  │  Subnet pública 1b       │  10.0.2.0/24          │
              │  │  (reservada — ALB/ASG)   │                        │
              │  └─────────────────────────┘                        │
              │                                                      │
              │  ┌─────────────────────────┐                        │
              │  │  Subnet privada 1a       │  10.0.11.0/24         │
              │  │  ┌───────────────────┐  │                        │
              │  │  │  RDS PostgreSQL 15 │  │  sg-db                │
              │  │  │  db.t3.micro       │  │  ← :5432  sg-app only │
              │  │  └───────────────────┘  │                        │
              │  └─────────────────────────┘                        │
              │                                                      │
              │  ┌─────────────────────────┐                        │
              │  │  Subnet privada 1b       │  10.0.12.0/24         │
              │  │  (RDS subnet group)      │                        │
              │  └─────────────────────────┘                        │
              └──────────────────────────────────────────────────────┘

  Fluxo:  Usuário → IGW → EC2:80 → container Moodle → RDS:5432
```

## Decisões de Design

| Componente | Escolha | Justificativa |
|---|---|---|
| Tipo de instância EC2 | `t3.micro` | Custo mínimo para ambiente de estudo; a carga do Learner Lab não exige mais do que 1 vCPU / 1 GB RAM. O swap de 2 GB complementa a memória para o Docker Compose. |
| Engine do banco de dados | RDS PostgreSQL 15 | Versão exigida pelo projeto; compatível com o ambiente Docker local (`docker-compose.yml`) e suportada pelo AWS Academy. |
| Classe da instância RDS | `db.t3.micro` | Menor custo disponível para RDS; suficiente para carga de desenvolvimento e testes. |
| AMI da EC2 | Amazon Linux 2023 (mais recente, x86_64) | AMI oficial e mantida pela AWS com suporte nativo a `dnf` e Docker; buscada dinamicamente via `data "aws_ami"` para sempre usar a versão mais recente. |
| Topologia de rede | 2 subnets públicas + 2 privadas | EC2 em subnet pública para receber tráfego HTTP/SSH; RDS em subnet privada por segurança; 2 AZs são exigidas pelo `aws_db_subnet_group` do RDS mesmo em implantação single-AZ. A segunda subnet pública fica reservada para ALB/Auto Scaling em produção. |
| Acesso IAM na EC2 | `LabInstanceProfile` (nome fixo) | O AWS Academy Learner Lab proíbe criação de recursos IAM. O profile `LabInstanceProfile` já existe no ambiente e concede as permissões necessárias à instância. |

## Componentes

### VPC

A VPC `moodle-vpc` usa o CIDR `10.0.0.0/16` com `enable_dns_hostnames = true` e `enable_dns_support = true`. O DNS habilitado é necessário para que o endpoint do RDS seja resolvível pela EC2 pelo hostname em vez do IP.

### Subnets

| Nome | Tipo | CIDR | AZ | Recurso hospedado |
|---|---|---|---|---|
| `moodle-public-0` | Pública | `10.0.1.0/24` | `us-east-1a` | EC2 (Moodle) |
| `moodle-public-1` | Pública | `10.0.2.0/24` | `us-east-1b` | Reservada (ALB/ASG) |
| `moodle-private-0` | Privada | `10.0.11.0/24` | `us-east-1a` | RDS PostgreSQL |
| `moodle-private-1` | Privada | `10.0.12.0/24` | `us-east-1b` | RDS subnet group |

As subnets públicas têm `map_public_ip_on_launch = true`. As privadas não têm rota para o Internet Gateway.

### Internet Gateway e Route Table

O Internet Gateway `moodle-igw` é associado à VPC e permite tráfego de entrada e saída pela internet. A Route Table `moodle-rt-public` define a rota `0.0.0.0/0 → IGW` e está associada às duas subnets públicas. As subnets privadas não têm Route Table com rota para o IGW, isolando o RDS da internet.

### Security Group — EC2

**`moodle-sg-app`** — regras de ingresso:

| Protocolo | Porta | Origem | Descrição |
|---|---|---|---|
| TCP | 80 | `0.0.0.0/0` | HTTP público para o Moodle |
| TCP | 22 | `<ssh_allowed_cidr>/32` | SSH restrito ao IP do operador |

Egresso: todo tráfego liberado (`0.0.0.0/0`), necessário para que a EC2 acesse o RDS, o Docker Hub e o GitHub durante o provisionamento.

### Security Group — RDS

**`moodle-sg-db`** — regras de ingresso:

| Protocolo | Porta | Origem | Descrição |
|---|---|---|---|
| TCP | 5432 | `sg-app` (referência ao SG) | PostgreSQL exclusivo para a EC2 |

A origem é o ID do `sg-app`, não um CIDR. Isso significa que apenas instâncias com esse security group podem alcançar o banco, independente do IP — princípio do menor privilégio aplicado à camada de rede.

### Instância EC2

- **AMI:** Amazon Linux 2023 mais recente (x86_64, HVM), buscada dinamicamente
- **Tipo:** `t3.micro`
- **Subnet:** `moodle-public-0` (10.0.1.0/24, us-east-1a)
- **IP público:** associado automaticamente (`associate_public_ip_address = true`)
- **IAM Instance Profile:** `LabInstanceProfile` (fixo, exigido pelo Learner Lab)
- **Volume raiz:** 20 GB gp3, deletado na terminação
- **user_data:** `user_data.sh` renderizado via `templatefile()` com as variáveis do banco e do repositório

O `user_data.sh` executa no boot: cria swap de 2 GB, instala Docker e Docker Compose v2 via GitHub Releases, clona o repositório na branch configurada, gera `/opt/moodle/docker/.env` com as credenciais do banco e sobe os containers com `docker compose -f docker-compose.aws.yml up -d --build`.

### RDS PostgreSQL

- **Identifier:** `moodle-db`
- **Engine:** PostgreSQL 15
- **Classe:** `db.t3.micro`
- **Armazenamento:** 20 GB gp2
- **Multi-AZ:** não (ambiente de estudo)
- **`publicly_accessible`:** `false`
- **`skip_final_snapshot`:** `true` (ambiente efêmero do Learner Lab)
- **Subnet group:** abrange `moodle-private-0` e `moodle-private-1` (duas AZs, exigência da AWS)
- **Security group:** `moodle-sg-db`

## Segurança

**Isolamento de rede:** o RDS está em subnets privadas sem rota para o Internet Gateway. `publicly_accessible = false` impede que a AWS atribua um endpoint público à instância. O banco só é acessível de dentro da VPC, e apenas por instâncias no `sg-app`.

**Menor privilégio nos Security Groups:** o `sg-db` referencia o `sg-app` como origem, não um bloco CIDR. Isso restringe o acesso ao PostgreSQL exclusivamente à instância EC2, sem abrir faixas de IP. O SSH na EC2 aceita conexões somente do CIDR `/32` definido em `ssh_allowed_cidr`.

**Gerenciamento de credenciais:** `db_password` é declarada com `sensitive = true` e sem `default` no Terraform, forçando o fornecimento explícito. O valor real fica em `terraform.tfvars`, que está no `.gitignore`. No CI/CD (GitHub Actions), a senha é passada via GitHub Secrets como variável de ambiente `TF_VAR_db_password`, nunca escrita em arquivos versionados.

**Credenciais temporárias do Learner Lab:** o AWS Academy gera credenciais de sessão temporárias (`AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `AWS_SESSION_TOKEN`) com validade limitada. O `LabInstanceProfile` já associado à EC2 fornece permissões sem necessidade de criar usuários ou roles IAM adicionais — operação proibida no ambiente.

## Escalabilidade

**Limitações atuais:** a arquitetura usa uma única instância EC2 sem redundância, RDS single-AZ e state do Terraform armazenado localmente. O `t3.micro` tem 1 GB de RAM, o que limita a carga simultânea de usuários no Moodle.

**Para produção, as mudanças seriam:**

- **ALB + Auto Scaling Group:** adicionar um Application Load Balancer distribuindo tráfego entre instâncias EC2 nas duas subnets públicas (1a e 1b, já provisionadas). O Auto Scaling Group escalaria horizontalmente com base em CPU ou conexões ativas.
- **RDS Multi-AZ:** ativar `multi_az = true` no recurso `aws_db_instance`. O RDS cria automaticamente uma réplica síncrona na segunda AZ (já coberta pelo subnet group), eliminando o ponto único de falha no banco.
- **Backend S3 para o state:** adicionar um bloco `backend "s3"` em `versions.tf` com um bucket S3 e uma tabela DynamoDB para lock. Isso permite colaboração em equipe e elimina o risco de perda do `terraform.tfstate` local.
- **NAT Gateway:** adicionar um NAT Gateway na subnet pública para permitir que a EC2 acesse a internet sem IP público, aumentando o isolamento. Atualmente não implementado por custo (~US$ 32/mês).

## Custo Estimado

Região `us-east-1`, instâncias On-Demand, 730 horas/mês.

| Serviço | Tipo/Configuração | Custo estimado (USD/mês) |
|---|---|---|
| EC2 | `t3.micro`, On-Demand, 730 h | ~US$ 7,59 |
| EBS (volume raiz EC2) | 20 GB gp3 | ~US$ 1,60 |
| RDS PostgreSQL | `db.t3.micro`, 730 h | ~US$ 13,14 |
| Armazenamento RDS | 20 GB gp2 | ~US$ 2,30 |
| IPv4 público (EC2) | 1 endereço, 730 h | ~US$ 3,65 |
| VPC, subnets, IGW, Route Table, Security Groups | — | US$ 0,00 |
| **Total estimado** | | **~US$ 28,28/mês** |

> No AWS Academy Learner Lab, o custo não é cobrado em dinheiro real: os valores são descontados dos créditos do lab. Ao encerrar o lab ou terminar os recursos, o consumo de créditos para.
