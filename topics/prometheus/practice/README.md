# Prometheus practice

Scrape metrics, query them with PromQL and write an alert that really fires.

**You need:** Docker and `curl`. Port 19090 must be free.

```bash
mkdir -p /tmp/prometheus-practice && cd /tmp/prometheus-practice
chmod 755 .
docker network create prom-practice
docker run -d --name node --network prom-practice prom/node-exporter:v1.9.1
cat > prometheus.yml <<'YAML'
global:
  scrape_interval: 2s
  evaluation_interval: 2s
rule_files:
  - rules*.yml
scrape_configs:
  - job_name: prometheus
    static_configs:
      - targets: ["localhost:9090"]
YAML
docker run -d --name prom --network prom-practice -p 19090:9090 -v "$PWD:/etc/prometheus:ro" prom/prometheus:v3.5.0 \
  --config.file=/etc/prometheus/prometheus.yml --web.enable-lifecycle
# ask the running server to re-read its files
reload() { curl -fsS -X POST http://localhost:19090/-/reload && sleep 8; }
# run a PromQL query
q() { curl -fsS http://localhost:19090/api/v1/query --data-urlencode "query=$1"; }
sleep 8
```

The web UI is at <http://localhost:19090>.

## Exercise 1: Add a scrape job (beginner)

Make Prometheus collect metrics from the `node` container on port 9100.

<details markdown="1">
<summary>Solution</summary>

```bash
cat >> prometheus.yml <<'YAML'
  - job_name: node
    static_configs:
      - targets: ["node:9100"]
YAML
reload
```

</details>

**Check:** `up` is 1 for the new job.

```bash
q 'up{job="node"}' | grep -E '"value":\[[0-9.]+,"1"\]'
```

## Exercise 2: Rates from counters (beginner)

Show how many HTTP requests per second Prometheus itself is serving.

<details markdown="1">
<summary>Solution</summary>

A counter only goes up, so ask for its `rate` over a window.

```bash
sleep 10
q 'sum(rate(prometheus_http_requests_total[1m]))' > rate.json
```

</details>

**Check:**

```bash
grep '"status":"success"' rate.json
grep '"value"' rate.json
```

## Exercise 3: Percentage of memory used (intermediate)

Write one query that returns the memory usage of the node as a percentage.

<details markdown="1">
<summary>Solution</summary>

```bash
q '100 * (1 - node_memory_MemAvailable_bytes / node_memory_MemTotal_bytes)' > memory.json
```

</details>

**Check:**

```bash
grep -E '"value":\[[0-9.]+,"[0-9]{1,2}(\.[0-9]+)?"\]' memory.json
```

## Exercise 4: Alert when something is down (intermediate)

Add an alert `InstanceDown` that fires when a job stays down for 5 seconds, then stop `node` to prove it.

<details markdown="1">
<summary>Solution</summary>

```bash
cat > rules-alerts.yml <<'YAML'
groups:
  - name: availability
    rules:
      - alert: InstanceDown
        expr: up == 0
        for: 5s
        labels:
          severity: critical
        annotations:
          summary: "{{ $labels.job }} on {{ $labels.instance }} is down"
YAML
reload
docker stop node
sleep 15
```

</details>

**Check:**

```bash
curl -fsS http://localhost:19090/api/v1/alerts | grep '"state":"firing"'
docker start node
```

## Exercise 5: Recording rules (advanced)

Precompute the memory query as `instance:memory_used:percent` so dashboards stay fast.

<details markdown="1">
<summary>Solution</summary>

```bash
cat > rules-recording.yml <<'YAML'
groups:
  - name: precomputed
    rules:
      - record: instance:memory_used:percent
        expr: 100 * (1 - node_memory_MemAvailable_bytes / node_memory_MemTotal_bytes)
YAML
docker exec prom promtool check rules /etc/prometheus/rules-recording.yml
reload
```

</details>

**Check:**

```bash
q 'instance:memory_used:percent' | grep '"instance":"node:9100"'
```

## Clean up

```bash
docker rm -f -v prom node
docker network rm prom-practice
cd /tmp && rm -rf /tmp/prometheus-practice
```

## Go further

- [PromQL basics](https://prometheus.io/docs/prometheus/latest/querying/basics/)
- [Alerting rules](https://prometheus.io/docs/prometheus/latest/configuration/alerting_rules/)
