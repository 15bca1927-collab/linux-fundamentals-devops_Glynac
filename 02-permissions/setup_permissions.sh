#!/usr/bin/env bash
set -euo pipefail

GROUP_NAME="appgroup"
APP_USER="appuser"
APP_DIR="/opt/demo-app"

if ! getent group "$GROUP_NAME" >/dev/null; then
  sudo groupadd --system "$GROUP_NAME"
fi

if ! id "$APP_USER" >/dev/null 2>&1; then
  sudo useradd --system --gid "$GROUP_NAME" --shell /usr/sbin/nologin "$APP_USER"
fi

sudo usermod -aG "$GROUP_NAME" "$USER"

sudo mkdir -p "$APP_DIR/config" "$APP_DIR/logs"
echo "app ready" | sudo tee "$APP_DIR/health.txt" >/dev/null
echo "DB_HOST=localhost" | sudo tee "$APP_DIR/config/app.conf" >/dev/null

sudo chown -R root:"$GROUP_NAME" "$APP_DIR"
sudo chmod 2770 "$APP_DIR" "$APP_DIR/logs"
sudo chmod 750 "$APP_DIR/config"
sudo chmod 640 "$APP_DIR/health.txt" "$APP_DIR/config/app.conf"

echo "Permissions configured for $APP_DIR"
