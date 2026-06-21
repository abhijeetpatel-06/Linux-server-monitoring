# Linux Server Monitoring & Alerting using Prometheus & Grafana

A complete monitoring stack for Linux servers using **Prometheus** (metrics collection), **Node Exporter** (system metrics), **Alertmanager** (alert routing), and **Grafana** (visualization).

![Status](https://img.shields.io/badge/status-active-success)
![License](https://img.shields.io/badge/license-MIT-blue)

## Architecture

```
┌─────────────────┐      scrapes      ┌──────────────┐
│  Node Exporter   │ <───────────────  │  Prometheus  │
│  (:9100/metrics) │                   │    (:9090)   │
└─────────────────┘                    └──────┬───────┘
   runs on every                              │
   monitored server                  fires alerts │  queried by
                                               ▼          ▼
                                     ┌────────────────┐  ┌─────────┐
                                     │  Alertmanager  │  │ Grafana │
                                     │     (:9093)    │  │ (:3000) │
                                     └────────────────┘  └─────────┘
                                       │
                                       ▼
                              Email / Slack / Webhook
```

## Features

- Real-time CPU, memory, disk, and network monitoring
- Pre-built Grafana dashboard (Node Exporter Full)
- Alert rules for high CPU, low memory, low disk space, and host-down events
- Email/Slack notifications via Alertmanager
- Systemd services for production-grade reliability
- Easily extendable to monitor multiple servers

## Project Structure

```
linux-server-monitoring/
├── README.md
├── prometheus/
│   ├── prometheus.yml
│   └── alert_rules.yml
├── alertmanager/
│   └── alertmanager.yml
├── grafana/
│   └── dashboards/
│       └── node-exporter-full.json
├── scripts/
│   ├── install_node_exporter.sh
│   ├── install_prometheus.sh
│   ├── install_alertmanager.sh
│   └── install_grafana.sh
└── systemd/
    ├── node_exporter.service
    ├── prometheus.service
    └── alertmanager.service
```

## Quick Start

### 1. Clone this repo

```bash
git clone https://github.com/<your-username>/linux-server-monitoring.git
cd linux-server-monitoring
```

### 2. Install components (run on the relevant servers)

```bash
# On the server being monitored
chmod +x scripts/install_node_exporter.sh
sudo ./scripts/install_node_exporter.sh

# On the monitoring server
chmod +x scripts/install_prometheus.sh scripts/install_alertmanager.sh scripts/install_grafana.sh
sudo ./scripts/install_prometheus.sh
sudo ./scripts/install_alertmanager.sh
sudo ./scripts/install_grafana.sh
```

### 3. Configure targets

Edit `prometheus/prometheus.yml` and add the IP:port of every server's Node Exporter under the `node_exporter` job, then copy it to `/etc/prometheus/prometheus.yml` and restart:

```bash
sudo cp prometheus/prometheus.yml /etc/prometheus/prometheus.yml
sudo cp prometheus/alert_rules.yml /etc/prometheus/alert_rules.yml
sudo systemctl restart prometheus
```

### 4. Configure alert notifications

Edit `alertmanager/alertmanager.yml` with your email/Slack webhook details, then:

```bash
sudo cp alertmanager/alertmanager.yml /etc/alertmanager/alertmanager.yml
sudo systemctl restart alertmanager
```

### 5. Set up Grafana

1. Open `http://<server-ip>:3000` (default login `admin`/`admin`)
2. Add Prometheus as a data source: `http://localhost:9090`
3. Import the dashboard from `grafana/dashboards/node-exporter-full.json`, or use community dashboard ID **1860**

## Access Points

| Service | URL | Default Port |
|---|---|---|
| Prometheus | `http://<ip>:9090` | 9090 |
| Node Exporter | `http://<ip>:9100/metrics` | 9100 |
| Alertmanager | `http://<ip>:9093` | 9093 |
| Grafana | `http://<ip>:3000` | 3000 |

## Alert Rules Included

| Alert | Condition | Severity |
|---|---|---|
| `HighCPUUsage` | CPU > 85% for 2 minutes | warning |
| `HighMemoryUsage` | Memory usage > 85% for 2 minutes | warning |
| `LowDiskSpace` | Free disk < 10% on `/` for 5 minutes | critical |
| `InstanceDown` | Target unreachable for 1 minute | critical |

## Monitoring Multiple Servers

Install Node Exporter on each additional server, then add an entry under `scrape_configs` → `node_exporter` → `targets` in `prometheus/prometheus.yml`:

```yaml
- job_name: 'node_exporter'
  static_configs:
    - targets:
        - '10.0.0.11:9100'
        - '10.0.0.12:9100'
        - '10.0.0.13:9100'
```

## Screenshots

_Add screenshots of your Grafana dashboard here once deployed (`docs/screenshot-dashboard.png`)._

## Tech Stack

- [Prometheus](https://prometheus.io/) — metrics collection & alert evaluation
- [Node Exporter](https://github.com/prometheus/node_exporter) — host metrics exporter
- [Alertmanager](https://github.com/prometheus/alertmanager) — alert deduplication & routing
- [Grafana](https://grafana.com/) — dashboards & visualization

## License

This project is licensed under the MIT License — see [LICENSE](LICENSE).

## Author

Built as a hands-on DevOps/SRE monitoring project. Contributions and issues welcome.
