# Prometheus

Prometheus collects numbers from your systems every few seconds and tells you when something is wrong: how many requests, how many errors, how full is the disk.

<!-- tested -->

## In short

Your app shows its numbers as plain text on a page, usually `/metrics`. Prometheus visits that page again and again (it **scrapes** it) and stores each number with the time. You ask questions with **PromQL**, draw them in [Grafana](../grafana/README.md), and write rules that raise an alert.

Because Prometheus fetches the numbers itself, it also knows when an app does **not** answer. That is the metric `up`.

```mermaid
flowchart LR
  T[Apps and exporters] -- /metrics --> P[Prometheus]
  D[Service discovery] --> P
  P --> S[(Time series)]
  P --> R[Alert rules] --> A[Alertmanager] --> N[Chat or phone]
  G[Grafana] -- PromQL --> P
```

| Word | Meaning |
| :-- | :-- |
| **Metric** | A number with a name, such as `http_requests_total` |
| **Label** | A detail of a metric: `{status="500", path="/pay"}` |
| **Counter** | Only goes up: requests, errors. Ask for its `rate()` |
| **Gauge** | Goes up and down: memory, temperature, queue length |
| **Histogram** | Sorts values into groups, to answer "how slow are the slowest 5%?" |
| **Exporter** | A helper that shows the numbers of something that cannot do it, like Linux or PostgreSQL |

## Try it

You need Docker, `curl` and `jq`. Port 18091 must be free. Prometheus watches itself, and one address where nothing answers:

```bash
rm -rf /tmp/prometheus-lesson && mkdir /tmp/prometheus-lesson && cd /tmp/prometheus-lesson
cat > prometheus.yml <<'YAML'
global:
  scrape_interval: 2s
  evaluation_interval: 2s
rule_files: [alerts.yml]
scrape_configs:
  - job_name: healthy
    static_configs: [{ targets: ["localhost:9090"] }]
  - job_name: broken
    static_configs: [{ targets: ["localhost:9999"] }]
YAML
cat > alerts.yml <<'YAML'
groups:
  - name: basics
    rules:
      - alert: TargetDown
        expr: up == 0
        for: 5s
        annotations:
          summary: "{{ $labels.job }} does not answer"
YAML
chmod 755 . && chmod 644 *.yml
docker run -d --name prometheus-lesson -p 127.0.0.1:18091:9090 \
  -v "$PWD:/etc/prometheus:ro" prom/prometheus:v3.9.1
sleep 20
```

Open [localhost:18091](http://localhost:18091), or ask from the terminal. Who answers?

```bash
ask() { curl -fsS http://localhost:18091/api/v1/query --data-urlencode "query=$1" | jq -r '.data.result[] | "\(.metric.job): \(.value[1])"'; }
ask up
```

```text
healthy: 1
broken: 0
```

And the alert, which only fires after five seconds, so that a short hiccup wakes nobody up:

```bash
curl -fsS http://localhost:18091/api/v1/alerts | jq -r '.data.alerts[] | "\(.state): \(.annotations.summary)"' | tee alert.txt
grep -q 'firing: broken does not answer' alert.txt
```

How many requests per second does Prometheus itself get?

```bash
ask 'sum by (job) (rate(prometheus_http_requests_total[30s]))'
```

Clean up:

```bash
docker rm -f prometheus-lesson
```

## Questions you will ask every day

```promql
up == 0                                                    # who does not answer?
sum(rate(http_requests_total[5m]))                         # requests per second
sum(rate(http_requests_total{status=~"5.."}[5m]))
  / sum(rate(http_requests_total[5m]))                     # which share of them fails?
histogram_quantile(0.95,
  sum by (le) (rate(http_request_duration_seconds_bucket[5m])))   # 95% are faster than this
predict_linear(node_filesystem_avail_bytes[6h], 24*3600) < 0      # is the disk full tomorrow?
```

The names depend on your app. Look at its `/metrics` page to see them.

## Mistakes that hurt

| Mistake | What happens | Better |
| :-- | :-- | :-- |
| A user ID or email as a label | Every value is a new series. Memory runs out | Only labels with few values, such as the status |
| Drawing a counter without `rate()` | A line that only goes up, and jumps to 0 after a restart | `rate(...[5m])` |
| An alert for high CPU | It wakes you, although no user has a problem | Alert on what users feel: errors, slow answers, no answer |
| Only `up == 0` | When a target disappears completely, there is no 0, and no alert | Add `absent()`, see [step 8](../../getting-started/08-monitoring.md) |
| Nobody watches Prometheus | It stops, and everything looks quiet | An alert that always fires, and a service that calls you when it stops |

## Is Prometheus the right tool?

For numbers over time, yes. It does not store log lines ([ELK](../elk/README.md) or Loki do), and it does not follow one request through many services (that is tracing). It keeps data for 15 days by default. For years of data, add a long-term store such as Thanos or Mimir.

## Learn more

- **Do it with a real app:** [step 8 of the learning path](../../getting-started/08-monitoring.md)
- **Exercises with solutions:** [rates, memory, alerts, recording rules](./practice/README.md)
- **More examples:** [on Kubernetes with Helm](./basics/), [advanced](./advanced/)
- **Next tools:** [Grafana](../grafana/README.md) for dashboards
- **Official:** [first steps](https://prometheus.io/docs/introduction/first_steps/), [query examples](https://prometheus.io/docs/prometheus/latest/querying/examples/), [good alerts](https://prometheus.io/docs/practices/alerting/)
- **Cheat sheet:** [PromQL by PromLabs](https://promlabs.com/promql-cheat-sheet/)
- **Book:** _Prometheus: Up & Running_ by Julien Pivotto and Brian Brazil (O'Reilly)
