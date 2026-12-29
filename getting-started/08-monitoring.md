# Step 8: Know that the app is down before your users tell you

Your app runs in three copies. Is anybody using it? Is it healthy right now? **Prometheus** asks every copy for its numbers every few seconds, keeps them, and raises an alarm when a rule is broken.

## Install Prometheus

You already know how. Somebody else wrote the chart, and you bring the values:

```bash
cd ~/devops-path && export KUBECONFIG=~/devops-path/kubeconfig
cat > monitoring.yaml <<'YAML'
server:
  service: { type: NodePort, nodePort: 30083 }
  persistentVolume: { enabled: false } # fine for learning, not for real use
  global: { scrape_interval: 5s, scrape_timeout: 4s, evaluation_interval: 5s }
alertmanager: { enabled: false } # it would send the alarm to your chat or phone
kube-state-metrics: { enabled: false }
prometheus-node-exporter: { enabled: false }
prometheus-pushgateway: { enabled: false }
serverFiles:
  alerting_rules.yml:
    groups:
      - name: hello
        rules:
          - alert: HelloIsDown
            expr: absent(up{namespace="live", app="hello"} == 1)
            for: 15s
            annotations:
              summary: No copy of the live app answers
YAML
helm upgrade --install prometheus prometheus --repo https://prometheus-community.github.io/helm-charts \
  -n monitoring --create-namespace -f monitoring.yaml --wait --timeout 5m
```

How does Prometheus find your app? Look at `chart/templates/app.yaml`: the note `prometheus.io/scrape: "true"` invites it to read the page `/metrics` of every copy.

## Ask questions

Create some visits, then open [localhost:8083](http://localhost:8083) in your browser:

```bash
./visit.sh 30
```

Paste these questions into the **Query** page, and look at the **Graph** tab:

| Question | Query |
| :-- | :-- |
| Which copies answer? | `up{namespace="live"}` |
| How many visits per second? | `sum(rate(visits_total{namespace="live"}[1m]))` |
| Is the work shared fairly? | `rate(visits_total{namespace="live"}[1m])` |

`visits_total` only goes up, and starts at 0 when a copy restarts. That is why you ask for the `rate`, and not for the number itself.

The same question from a terminal:

```bash
cat > ask.sh <<'SH'
#!/usr/bin/env bash
# Ask Prometheus a question
curl -fsS http://localhost:8083/api/v1/query --data-urlencode "query=$1"
SH
chmod +x ask.sh
./ask.sh 'up{namespace="live"}'
```

**Check:** Prometheus sees three healthy copies, and their visits.

```bash
sleep 10
./ask.sh 'sum(up{namespace="live"})' | grep -q '"3"'
./ask.sh 'sum(visits_total{namespace="live"}) > 50' | grep -q '"value"'
```

## Make the alarm go off

Somebody makes a mistake and stops the live app:

```bash
kubectl scale deployment/hello -n live --replicas 0
sleep 60
curl -s http://localhost:8083/api/v1/alerts
```

Open the **Alerts** page: `HelloIsDown` is **firing**.

The rule uses `absent`, "there is no such answer". Many teams write `up == 0` instead. When all copies are gone, there is nothing left that could be 0, and that alarm stays silent on the worst day.

**Check:** the alarm is firing. Then repair the app, and the alarm stops.

```bash
curl -fsS http://localhost:8083/api/v1/alerts | grep -q '"state":"firing"'
kubectl scale deployment/hello -n live --replicas 3
kubectl rollout status deployment/hello -n live --timeout 120s
sleep 30
curl -fsS http://localhost:8083/api/v1/alerts | grep -q '"alerts":\[\]'
git add monitoring.yaml ask.sh
git commit -m "feat: monitor the live app and raise an alarm"
```

## You did it

You took an app from one file to a system that is tested, packed, checked, released without downtime, and watched. DevOps engineers do the same every day, with bigger apps.

```bash
git log --oneline
```

Every line in that list is something you can now explain. Put the repository on your GitHub profile, and write in its README what you made and what you broke.

## Clean up

```bash
kind delete cluster --name devops-path
```

Your code stays in `~/devops-path`.

## Where to go next

| You want to | Go to |
| :-- | :-- |
| Practise finding problems | [Break-and-fix labs](../labs/README.md): ten real errors, and you repair them |
| Create servers and networks from code | [Terraform](../topics/terraform/README.md), then [Ansible](../topics/ansible/README.md) |
| Let Git release your app | [Argo CD](../topics/argocd/README.md) |
| See your numbers on a dashboard | [Grafana](../topics/grafana/README.md) |
| Work with a cloud | [AWS](../topics/aws/README.md), [Azure](../topics/azure/README.md) or [Google Cloud](../topics/gcp/README.md) |
| See complete projects | [devopsproject.tungbq.dev](https://devopsproject.tungbq.dev/) |

Did the path help you? [A star on GitHub](https://github.com/tungbq/devops-basics) helps others find it.
