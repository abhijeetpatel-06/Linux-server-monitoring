#!/bin/bash
# Installs Grafana OSS via the official APT repository (Debian/Ubuntu).
# Run on the monitoring server.
set -e

echo ">> Installing prerequisites..."
sudo apt-get update
sudo apt-get install -y apt-transport-https software-properties-common wget gpg

echo ">> Adding Grafana APT repository..."
sudo mkdir -p /etc/apt/keyrings/
wget -q -O - https://apt.grafana.com/gpg.key | gpg --dearmor | sudo tee /etc/apt/keyrings/grafana.gpg > /dev/null
echo "deb [signed-by=/etc/apt/keyrings/grafana.gpg] https://apt.grafana.com stable main" | sudo tee /etc/apt/sources.list.d/grafana.list

echo ">> Installing Grafana..."
sudo apt-get update
sudo apt-get install -y grafana

echo ">> Enabling and starting Grafana..."
sudo systemctl daemon-reload
sudo systemctl enable --now grafana-server

echo ">> Grafana installed and running on port 3000."
echo ">> Visit http://localhost:3000 (default login: admin / admin)"
echo ">> Add Prometheus data source at: http://localhost:9090"
echo ">> Import dashboard ID 1860 (Node Exporter Full) or use grafana/dashboards/node-exporter-full.json"
