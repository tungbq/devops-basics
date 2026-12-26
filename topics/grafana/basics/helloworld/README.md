# Install Grafana with Prometheus (Hello World)

## On docker - via Docker compose

- See run `cd installation/docker-compose; ./install.sh`

## On K8s - via Helm

The [kube-prometheus-stack](https://github.com/prometheus-community/helm-charts/tree/main/charts/kube-prometheus-stack) chart installs Prometheus, Grafana and Alertmanager already connected, with dashboards for the cluster.

```bash
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo update
helm install monitoring prometheus-community/kube-prometheus-stack \
  --namespace monitoring --create-namespace --wait
```

Get the `admin` password and open Grafana at http://localhost:3000:

```bash
kubectl get secret -n monitoring monitoring-grafana -o jsonpath='{.data.admin-password}' | base64 -d; echo
kubectl port-forward -n monitoring service/monitoring-grafana 3000:80
```

Clean up with `helm uninstall monitoring -n monitoring`.

# Practice with Grafana

- Install Grafana and Prometheus, via [docker-compose](https://github.com/tungbq/devops-basics/tree/main/topics/grafana/basics/helloworld/installation/docker-compose)
- Add Prometheus as data source in Grafana UI at http://localhost:3000 (admin/admin)
- Create a simple dashboard to visualize Prometheus metrics
