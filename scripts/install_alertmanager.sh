#!/bin/bash
# Installs Alertmanager as a systemd service.
# Run on the monitoring server.
set -e

VERSION="0.27.0"
ARCH="linux-amd64"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(dirname "$SCRIPT_DIR")"

echo ">> Creating alertmanager user..."
sudo useradd --no-create-home --shell /bin/false alertmanager 2>/dev/null || true
sudo mkdir -p /etc/alertmanager /var/lib/alertmanager

echo ">> Downloading Alertmanager v${VERSION}..."
cd /tmp
wget -q "https://github.com/prometheus/alertmanager/releases/download/v${VERSION}/alertmanager-${VERSION}.${ARCH}.tar.gz"
tar xzf "alertmanager-${VERSION}.${ARCH}.tar.gz"

echo ">> Installing binaries..."
sudo cp "alertmanager-${VERSION}.${ARCH}/alertmanager" "alertmanager-${VERSION}.${ARCH}/amtool" /usr/local/bin/

echo ">> Copying config from repo (EDIT THIS FILE WITH YOUR EMAIL/SLACK DETAILS FIRST)..."
sudo cp "$REPO_ROOT/alertmanager/alertmanager.yml" /etc/alertmanager/alertmanager.yml

sudo chown -R alertmanager:alertmanager /etc/alertmanager /var/lib/alertmanager
sudo chown alertmanager:alertmanager /usr/local/bin/alertmanager /usr/local/bin/amtool

rm -rf "alertmanager-${VERSION}.${ARCH}" "alertmanager-${VERSION}.${ARCH}.tar.gz"

echo ">> Creating systemd service..."
sudo tee /etc/systemd/system/alertmanager.service > /dev/null <<EOF
[Unit]
Description=Alertmanager
After=network.target

[Service]
User=alertmanager
Group=alertmanager
Type=simple
ExecStart=/usr/local/bin/alertmanager \\
  --config.file=/etc/alertmanager/alertmanager.yml \\
  --storage.path=/var/lib/alertmanager/
Restart=on-failure

[Install]
WantedBy=multi-user.target
EOF

sudo systemctl daemon-reload
sudo systemctl enable --now alertmanager

echo ">> Alertmanager installed and running on port 9093."
echo ">> Remember to restart Prometheus so it picks up the alertmanager target."
