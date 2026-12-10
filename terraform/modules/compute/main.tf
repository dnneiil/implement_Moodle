# TODO: recursos de compute (AMI, EC2) para hospedar o Moodle

data "aws_ami" "al2023" {
  # TODO: busca a AMI mais recente do Amazon Linux 2023 x86_64
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

resource "aws_instance" "moodle" {
  # TODO: instância EC2 com user_data para provisionar o Moodle via Docker Compose
  ami                         = data.aws_ami.al2023.id
  instance_type               = "t3.micro"
  subnet_id                   = var.public_subnet_id
  vpc_security_group_ids      = [var.sg_app_id]
  iam_instance_profile        = "LabInstanceProfile"
  key_name                    = var.key_name
  associate_public_ip_address = true

  user_data = templatefile("${path.module}/user_data.sh", {
    db_host     = var.db_host
    db_port     = var.db_port
    db_name     = var.db_name
    db_username = var.db_username
    db_password = var.db_password
    repo_url    = var.repo_url
    repo_branch = var.repo_branch
  })

  root_block_device {
    volume_type           = "gp3"
    volume_size           = 20
    delete_on_termination = true
  }

  tags = {
    Name    = "${var.project_name}-moodle"
    Project = var.project_name
  }
}
