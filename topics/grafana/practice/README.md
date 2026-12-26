# Grafana practice

Set up data sources, dashboards, variables and alerts as code, using Grafana's HTTP API.

**You need:** Docker and `curl`. Port 13000 must be free.

```bash
mkdir -p /tmp/grafana-practice && cd /tmp/grafana-practice
docker network create grafana-practice
docker run -d --name grafana --network grafana-practice -p 13000:3000 \
  -e GF_SECURITY_ADMIN_PASSWORD=practice-only grafana/grafana:12.1.0
api() { curl -fsS -u admin:practice-only -H 'Content-Type: application/json' "http://localhost:13000/api/$1" "${@:2}"; }
until api health >/dev/null 2>&1; do sleep 2; done
```

You can watch every step in the UI at <http://localhost:13000> (user `admin`, password `practice-only`).

## Exercise 1: Add a data source (beginner)

Add the built-in TestData source, which produces sample series without any database.

<details markdown="1">
<summary>Solution</summary>

```bash
api datasources -d '{"name":"TestData","type":"grafana-testdata-datasource","uid":"testdata","access":"proxy","isDefault":true}'
```

</details>

**Check:**

```bash
api datasources/uid/testdata | grep '"name":"TestData"'
```

## Exercise 2: Create a dashboard from JSON (beginner)

Create a dashboard called `Service health` with one time series panel.

<details markdown="1">
<summary>Solution</summary>

```bash
cat > dashboard.json <<'JSON'
{
  "overwrite": true,
  "dashboard": {
    "uid": "service-health",
    "title": "Service health",
    "panels": [{
      "id": 1,
      "title": "Requests",
      "type": "timeseries",
      "gridPos": {"h": 8, "w": 12, "x": 0, "y": 0},
      "datasource": {"uid": "testdata"},
      "targets": [{"refId": "A", "scenarioId": "random_walk"}]
    }]
  }
}
JSON
api dashboards/db -d @dashboard.json
```

</details>

**Check:**

```bash
api dashboards/uid/service-health | grep '"title":"Service health"'
```

## Exercise 3: Add a variable (intermediate)

Add an `env` drop-down with `dev` and `prod`, and use it in the panel title.

<details markdown="1">
<summary>Solution</summary>

```bash
sed -i 's/"title": "Requests",/"title": "Requests in $env",/' dashboard.json
sed -i 's/"title": "Service health",/"title": "Service health",\n    "templating": {"list": [{"name": "env", "type": "custom", "query": "dev,prod", "current": {"text": "dev", "value": "dev"}}]},/' dashboard.json
api dashboards/db -d @dashboard.json
```

</details>

**Check:**

```bash
api dashboards/uid/service-health | grep '"name":"env"'
```

## Exercise 4: Provision from files (intermediate)

Start a second Grafana that has the data source on first boot, with no API calls or clicking.

<details markdown="1">
<summary>Solution</summary>

```bash
mkdir -p provisioning/datasources
cat > provisioning/datasources/testdata.yml <<'YAML'
apiVersion: 1
datasources:
  - name: Provisioned
    type: grafana-testdata-datasource
    uid: provisioned
YAML
chmod -R a+rX provisioning
docker run -d --name grafana-provisioned --network grafana-practice \
  -e GF_SECURITY_ADMIN_PASSWORD=practice-only -v "$PWD/provisioning:/etc/grafana/provisioning:ro" grafana/grafana:12.1.0
until docker exec grafana-provisioned curl -fsS localhost:3000/api/health >/dev/null 2>&1; do sleep 2; done
```

</details>

**Check:**

```bash
docker exec grafana-provisioned curl -fsS -u admin:practice-only localhost:3000/api/datasources | grep '"uid":"provisioned"'
```

## Exercise 5: Manage folders and permissions (advanced)

Create a folder for a team and move the dashboard into it, so access can be granted per folder.

<details markdown="1">
<summary>Solution</summary>

```bash
api folders -d '{"uid":"payments","title":"Payments team"}'
sed -i 's/"overwrite": true,/"overwrite": true,\n  "folderUid": "payments",/' dashboard.json
api dashboards/db -d @dashboard.json
```

</details>

**Check:**

```bash
api dashboards/uid/service-health | grep '"folderUid":"payments"'
```

## Clean up

```bash
docker rm -f -v grafana grafana-provisioned
docker network rm grafana-practice
cd /tmp && rm -rf /tmp/grafana-practice
```

## Go further

- [Import dashboards](https://grafana.com/docs/grafana/latest/dashboards/build-dashboards/import-dashboards/)
- [Alerting](https://grafana.com/docs/grafana/latest/alerting/)
- [Variables](https://grafana.com/docs/grafana/latest/variables/)
- [Provisioning](https://grafana.com/docs/grafana/latest/administration/provisioning/#dashboards)
