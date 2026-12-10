#!/usr/bin/env bash
# TODO: provisionamento da EC2 — swap, Docker, Docker Compose, clone do repo e start do Moodle
set -euxo pipefail

# ---------------------------------------------------------------------------
# 1. Swap de 2 GB
# ---------------------------------------------------------------------------
fallocate -l 2G /swapfile
chmod 600 /swapfile
mkswap /swapfile
swapon /swapfile
echo '/swapfile none swap sw 0 0' >> /etc/fstab

# ---------------------------------------------------------------------------
# 2. Docker e Git
# ---------------------------------------------------------------------------
dnf install -y docker git
systemctl enable --now docker

# ---------------------------------------------------------------------------
# 3. Docker Compose v2 como plugin
# ---------------------------------------------------------------------------
COMPOSE_VERSION=$$(curl -fsSL https://api.github.com/repos/docker/compose/releases/latest \
  | grep '"tag_name"' | sed 's/.*"tag_name": *"\(.*\)".*/\1/')
COMPOSE_DIR=/usr/local/lib/docker/cli-plugins
mkdir -p "$${COMPOSE_DIR}"
curl -fsSL "https://github.com/docker/compose/releases/download/$${COMPOSE_VERSION}/docker-compose-linux-x86_64" \
  -o "$${COMPOSE_DIR}/docker-compose"
chmod +x "$${COMPOSE_DIR}/docker-compose"

BUILDX_VERSION=$$(curl -fsSL https://api.github.com/repos/docker/buildx/releases/latest \
  | grep '"tag_name"' | sed 's/.*"tag_name": *"v\(.*\)".*/\1/')
curl -fsSL "https://github.com/docker/buildx/releases/download/v$${BUILDX_VERSION}/buildx-v$${BUILDX_VERSION}.linux-amd64" \
  -o "$${COMPOSE_DIR}/docker-buildx"
chmod +x "$${COMPOSE_DIR}/docker-buildx"

# ---------------------------------------------------------------------------
# 4. Clone do repositório
# ---------------------------------------------------------------------------
git clone -b ${repo_branch} ${repo_url} /opt/moodle

# ---------------------------------------------------------------------------
# 5. Arquivo .env para o Docker Compose
# ---------------------------------------------------------------------------
cat > /opt/moodle/docker/.env <<'ENVEOF'
MOODLE_DATABASE_HOST=${db_host}
MOODLE_DATABASE_PORT_NUMBER=${db_port}
MOODLE_DATABASE_NAME=${db_name}
MOODLE_DATABASE_USER=${db_username}
MOODLE_DATABASE_PASSWORD=${db_password}
MOODLE_SITE_NAME=Moodle AWS
ENVEOF

# ---------------------------------------------------------------------------
# 6. Iniciar aplicação
# ---------------------------------------------------------------------------
cd /opt/moodle/docker
docker compose -f docker-compose.aws.yml up -d --build
