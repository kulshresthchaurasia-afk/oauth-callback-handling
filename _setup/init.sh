#!/bin/bash
# Clones each app at the commit it was tested with and writes its .env with fresh random secrets.
# Safe to re-run: existing checkouts and .env files are left alone.
set -euo pipefail
umask 077
R="$(cd "$(dirname "$0")/.." && pwd)"; S="$R/_setup"; cd "$R"
rnd(){ openssl rand -hex "$1"; }
clone(){ # dir repo commit
  [ -d "$1/.git" ] && { echo "have $1"; return; }
  echo "clone $1"; git init -q "$1"
  git -C "$1" fetch -q --depth 1 "https://github.com/$2" "$3" && git -C "$1" checkout -q FETCH_HEAD || { rm -rf "$1"; return 1; }
}
clone open-higgsfield    wide-trace/open-higgsfield       b16a0efe4d7e2707b56f8ccb02387fd2a9d2eddf
clone open-seo           every-app/open-seo               0c8af8d291f42416aa86535eaf107b08538eaae0
clone openproject-docker opf/openproject-docker-compose   3f5c8a76d700c07b0e22ea92ddc1f028352762fb
clone chatwoot           chatwoot/chatwoot                be0edf5b330654f1ecbd9354f9a307a9e223398d
clone cap                CapSoftware/Cap                  647184ad3af0d5b72654919869c59cfb705c961d
clone appflowy-cloud     AppFlowy-IO/AppFlowy-Cloud       c5bcfd33edd46ced4a9b4fdb7ddb3bbf8c0326da
clone voicestudio        debpalash/VoiceStudio            d8ced3bec8717ae034271478a994c1d16c2d398e

[ -f open-seo/.env ] || printf 'PORT=3001\nDATAFORSEO_API_KEY=\nOPENSEO_TELEMETRY_DISABLED=1\nDO_NOT_TRACK=1\n' > open-seo/.env

[ -f openproject-docker/.env ] || { sed \
  -e "s|^SECRET_KEY_BASE=.*|SECRET_KEY_BASE=$(rnd 32)|" \
  -e "s|^COLLABORATIVE_SERVER_SECRET=.*|COLLABORATIVE_SERVER_SECRET=$(rnd 16)|" \
  -e 's|^PGDATA=.*|PGDATA=pgdata|' -e 's|^OPDATA=.*|OPDATA=opdata|' \
  -e 's|\(HOST__NAME=localhost:8080\).*|\1|' -e 's|^POSTGRES_VERSION=.*|POSTGRES_VERSION=18|' \
  openproject-docker/.env.example; echo 'OPENPROJECT_HSTS=false'; } > openproject-docker/.env

[ -f chatwoot/.env ] || sed \
  -e "s|^SECRET_KEY_BASE=.*|SECRET_KEY_BASE=$(rnd 64)|" -e 's|^FRONTEND_URL=.*|FRONTEND_URL=http://localhost:3020|' \
  -e "s|^REDIS_PASSWORD=.*|REDIS_PASSWORD=$(rnd 16)|" -e "s|^POSTGRES_PASSWORD=.*|POSTGRES_PASSWORD=$(rnd 16)|" \
  -e 's|^RAILS_ENV=.*|RAILS_ENV=production|' chatwoot/.env.example > chatwoot/.env

[ -f "$S/calcom.env" ] || cat > "$S/calcom.env" <<X
POSTGRES_PASSWORD=$(rnd 16)
NEXTAUTH_SECRET=$(rnd 32)
CALENDSO_ENCRYPTION_KEY=$(rnd 16)
CRON_API_KEY=$(rnd 16)
X

[ -f cap/.env ] || cat > cap/.env <<X
CAP_URL=http://localhost:3040
CAP_PORT=127.0.0.1:3040
MINIO_PORT=127.0.0.1:9000
MINIO_CONSOLE_PORT=127.0.0.1:9001
MYSQL_PASSWORD=$(rnd 16)
MYSQL_ROOT_PASSWORD=$(rnd 16)
MINIO_ROOT_PASSWORD=$(rnd 16)
DATABASE_ENCRYPTION_KEY=$(rnd 32)
NEXTAUTH_SECRET=$(rnd 32)
MEDIA_SERVER_WEBHOOK_SECRET=$(rnd 32)
X

[ -f appflowy-cloud/.env ] || sed \
  -e 's|^FQDN=.*|FQDN=localhost:8090|' -e "s|^POSTGRES_PASSWORD=.*|POSTGRES_PASSWORD=$(rnd 16)|" \
  -e 's|^AWS_ACCESS_KEY=.*|AWS_ACCESS_KEY=appflowy|' -e "s|^AWS_SECRET=.*|AWS_SECRET=$(rnd 16)|" \
  -e "s|^GOTRUE_ADMIN_PASSWORD=.*|GOTRUE_ADMIN_PASSWORD=$(rnd 8)|" -e "s|^GOTRUE_JWT_SECRET=.*|GOTRUE_JWT_SECRET=$(rnd 32)|" \
  -e 's|^NGINX_PORT=.*|NGINX_PORT=127.0.0.1:8090|' -e 's|^NGINX_TLS_PORT=.*|NGINX_TLS_PORT=127.0.0.1:8493|' \
  appflowy-cloud/deploy.env > appflowy-cloud/.env

[ -f voicestudio/deploy/.env ] || echo "OMNIVOICE_API_KEY=$(rnd 24)" > voicestudio/deploy/.env
echo "Ready. Start with: _setup/apps.sh up [app ...]"
