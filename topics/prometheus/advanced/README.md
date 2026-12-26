# Prometheus beyond the basics

Prometheus, a node exporter, Alertmanager and a small webhook receiver. You will write PromQL, use a recording rule, test an alert rule and watch an alert travel to a receiver.

Read [conf/rules.yml](./conf/rules.yml) and [conf/alertmanager.yml](./conf/alertmanager.yml) first.

## Start

```bash
cd topics/prometheus/advanced
docker compose up -d
```

Open http://localhost:9090/targets and wait until both targets are `UP`.

## 1. PromQL

Run these at http://localhost:9090/query:

| Question | Query |
|---|---|
| Which targets are up? | `up` |
| CPU seconds per second, by mode | `sum by (mode) (rate(node_cpu_seconds_total[1m]))` |
| Memory still available, in percent | `100 * node_memory_MemAvailable_bytes / node_memory_MemTotal_bytes` |
| Samples Prometheus stores per second | `rate(prometheus_tsdb_head_samples_appended_total[1m])` |

## 2. Recording rule

Query `instance:node_cpu_utilisation:ratio`. It is the CPU usage computed by the rule in `conf/rules.yml`, ready to use.

## 3. Test the rules before deploying them

```bash
docker compose exec prometheus promtool check rules /etc/prometheus/rules.yml
docker compose run --rm -v ./conf:/test:ro --entrypoint promtool prometheus test rules /test/rules.test.yml
```

[conf/rules.test.yml](./conf/rules.test.yml) feeds fake data to the rules and checks when the alert fires. You can run the same command in CI.

## 4. Fire an alert

```bash
docker compose stop node-exporter
sleep 45
docker compose logs webhook
```

The log shows `FIRING: node-exporter:9100 of job node is down`. You can also follow it at http://localhost:9090/alerts and http://localhost:9093.

Start the exporter again, and a `RESOLVED` line follows:

```bash
docker compose start node-exporter
sleep 30
docker compose logs webhook
```

## Change rules without a restart

```bash
curl -X POST http://localhost:9090/-/reload
```

## Try next

- Add an alert for low available memory and a test for it.
- Send `severity: warning` alerts to a second receiver with `routes`.
- Silence an alert in the Alertmanager UI and stop the exporter again.

## Clean up

```bash
docker compose down -v
```

## Reference

- [Alerting rules](https://prometheus.io/docs/prometheus/latest/configuration/alerting_rules/)
- [Unit testing rules](https://prometheus.io/docs/prometheus/latest/configuration/unit_testing_rules/)
- [Alertmanager configuration](https://prometheus.io/docs/alerting/latest/configuration/)
