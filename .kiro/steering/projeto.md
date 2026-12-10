# Regras do projeto
- Terraform >= 1.5, provider AWS ~> 5.0, regiao fixa us-east-1 (AWS Academy Learner Lab).
- PROIBIDO criar recursos IAM, Route53, ACM ou CloudFront. A EC2 usa iam_instance_profile = "LabInstanceProfile".
- Estrutura: terraform/{versions.tf,main.tf,variables.tf,outputs.tf} e terraform/modules/{networking,compute,database}/{main.tf,variables.tf,outputs.tf}.
- Todo arquivo .tf ou .sh dentro de terraform/ (exceto terraform/versions.tf) DEVE ter ao menos uma linha de comentario "# TODO:" (exigido pelos testes).
- Senhas somente via variaveis com sensitive = true e sem default. Nunca escrever credenciais no codigo.
- NAO execute comandos no terminal: apenas crie e edite arquivos. O usuario roda os comandos no WSL.
- Respostas curtas. Nao explique o codigo a menos que o usuario peca.
