#!/bin/bash
# Installs Prometheus Node Exporter as a systemd service.
# Run on every server you want to monitor.
set -e

VERSION="1.8.2"
ARCH="linux-amd64"

echo ">> Creating node_exporter user..."
sudo useradd --no-create-home --shell /bin/false node_exporter 2>/dev/null || true

echo ">> Downloading Node Exporter v${VERSION}..."
cd /tmp
wget -q "https://github.com/prometheus/node_exporter/releases/download/v${VERSION}/node_exporter-${VERSION}.${ARCH}.tar.gz"
tar xzf "node_exporter-${VERSION}.${ARCH}.tar.gz"

echo ">> Installing binary..."
sudo cp "node_exporter-${VERSION}.${ARCH}/node_exporter" /usr/local/bin/
sudo chown node_exporter:node_exporter /usr/local/bin/node_exporter
rm -rf "node_exporter-${VERSION}.${ARCH}" "node_exporter-${VERSION}.${ARCH}.tar.gz"

echo ">> Creating systemd service..."
sudo tee /etc/systemd/system/node_exporter.service > /dev/null <<EOF
[Unit]
Description=Prometheus Node Exporter
After=network.target

[Service]
User=node_exporter
Group=node_exporter
Type=simple
ExecStart=/usr/local/bin/node_exporter
Restart=on-failure

[Install]
WantedBy=multi-user.target
EOF

sudo systemctl daemon-reload
sudo systemctl enable --now node_exporter

echo ">> Node Exporter installed and running on port 9100."
echo ">> Verify with: curl http://localhost:9100/metrics"
