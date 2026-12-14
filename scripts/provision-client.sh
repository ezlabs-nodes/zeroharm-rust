#!/usr/bin/env bash
# ZeroHarm Enterprise Suite - Automated Multi-Client Provisioning Script (<30s)
# Usage:
#   sudo ./provision-client.sh --slug pt_tambang --domain ohs.tambang.co.id --port 8101
set -euo pipefail

SLUG=""
DOMAIN=""
PORT="8101"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --slug) SLUG="$2"; shift 2 ;;
    --domain) DOMAIN="$2"; shift 2 ;;
    --port) PORT="$2"; shift 2 ;;
    *) echo "Unknown arg: $1"; exit 1 ;;
  esac
done

if [[ -z "$SLUG" || -z "$DOMAIN" ]]; then
  echo "Usage: sudo $0 --slug <client_slug> --domain <ohs.client.co.id> --port <8101>"
  exit 1
fi

DB_NAME="zh_${SLUG}"
DB_USER="zh_u_${SLUG}"
DB_PASS="$(openssl rand -hex 20)"
SESSION_SECRET="$(openssl rand -hex 32)"
CLIENT_DIR="/opt/zeroharm/clients/${SLUG}"

echo "[1/5] Creating isolated PostgreSQL database (${DB_NAME})..."
sudo -u postgres psql -c "CREATE USER ${DB_USER} WITH PASSWORD '${DB_PASS}';" || true
sudo -u postgres psql -c "CREATE DATABASE ${DB_NAME} OWNER ${DB_USER};" || true

echo "[2/5] Preparing client directory (${CLIENT_DIR})..."
mkdir -p "${CLIENT_DIR}/storage"
cat > "${CLIENT_DIR}/.env" <<EOF
APP_NAME="ZeroHarm Enterprise Suite"
APP_ENV="production"
APP_HOST="127.0.0.1"
APP_PORT="${PORT}"
APP_DOMAIN="${DOMAIN}"
DATABASE_URL="postgres://${DB_USER}:${DB_PASS}@127.0.0.1:5432/${DB_NAME}"
SESSION_SECRET="${SESSION_SECRET}"
LICENSE_FILE_PATH="${CLIENT_DIR}/license.zhlic"
EOF
chmod 600 "${CLIENT_DIR}/.env"

echo "[3/5] Installing systemd service (zh-${SLUG}.service)..."
sed -e "s|{{SLUG}}|${SLUG}|g" -e "s|{{CLIENT_DIR}}|${CLIENT_DIR}|g" \
  /opt/zeroharm/scripts/zh-client.service > "/etc/systemd/system/zh-${SLUG}.service"
systemctl daemon-reload
systemctl enable --now "zh-${SLUG}.service"

echo "[4/5] Registering Caddy Reverse Proxy with Automatic HTTPS (${DOMAIN})..."
cat >> /etc/caddy/Caddyfile <<EOF

${DOMAIN} {
    encode gzip zstd
    reverse_proxy 127.0.0.1:${PORT}
}
EOF
systemctl reload caddy

echo "[5/5] Done. Next step: copy signed license.zhlic into ${CLIENT_DIR}/license.zhlic or upload at https://${DOMAIN}/settings/license"
