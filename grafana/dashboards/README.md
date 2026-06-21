# Grafana Dashboards

Drop exported dashboard JSON files here.

## Recommended starting point

Use the official **Node Exporter Full** community dashboard:

1. In Grafana, go to **Dashboards → New → Import**
2. Enter dashboard ID **1860**
3. Select your Prometheus data source
4. Click **Import**

## Exporting your own dashboard for this repo

Once you've customized panels in Grafana:

1. Open the dashboard → **Share → Export** → **Save to file**
2. Save the JSON here as `node-exporter-full.json` (or a descriptive name)
3. Commit it so the dashboard ships with the project and can be re-imported on any new Grafana instance
