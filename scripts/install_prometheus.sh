#!/bin/bash
# Installs Prometheus as a systemd service.
# Run on the monitoring server.
set -e

VERSION="2.54.1"
ARCH="linux-amd64"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(dirname "$SCRIPT_DIR")"

echo ">> Creating prometheus user..."
sudo useradd --no-create-home --shell /bin/false prometheus 2>/dev/null || true
sudo mkdir -p /etc/prometheus /var/lib/prometheus

echo ">> Downloading Prometheus v${VERSION}..."
cd /tmp
wget -q "https://github.com/prometheus/prometheus/releases/download/v${VERSION}/prometheus-${VERSION}.${ARCH}.tar.gz"
tar xzf "prometheus-${VERSION}.${ARCH}.tar.gz"
cd "prometheus-${VERSION}.${ARCH}"

echo ">> Installing binaries..."
sudo cp prometheus promtool /usr/local/bin/
sudo cp -r consoles console_libraries /etc/prometheus/

echo ">> Copying config from repo..."
sudo cp "$REPO_ROOT/prometheus/prometheus.yml" /etc/prometheus/prometheus.yml
sudo cp "$REPO_ROOT/prometheus/alert_rules.yml" /etc/prometheus/alert_rules.yml

sudo chown -R prometheus:prometheus /etc/prometheus /var/lib/prometheus
sudo chown prometheus:prometheus /usr/local/bin/prometheus /usr/local/bin/promtool

cd /tmp
rm -rf "prometheus-${VERSION}.${ARCH}" "prometheus-${VERSION}.${ARCH}.tar.gz"

echo ">> Creating systemd service..."
sudo tee /etc/systemd/system/prometheus.service > /dev/null <<EOF
[Unit]
Description=Prometheus
After=network.target

[Service]
User=prometheus
Group=prometheus
Type=simple
ExecStart=/usr/local/bin/prometheus \\
  --config.file=/etc/prometheus/prometheus.yml \\
  --storage.tsdb.path=/var/lib/prometheus/ \\
  --web.console.templates=/etc/prometheus/consoles \\
  --web.console.libraries=/etc/prometheus/console_libraries
Restart=on-failure

[Install]
WantedBy=multi-user.target
EOF

sudo systemctl daemon-reload
sudo systemctl enable --now prometheus

echo ">> Prometheus installed and running on port 9090."
echo ">> Visit http://localhost:9090/targets to verify scrape targets."
