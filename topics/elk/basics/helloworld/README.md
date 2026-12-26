# Install ELK stack

## On docker - via Docker compose

- See run `cd installation/docker-compose; ./install.sh`

## On K8s - via the Elastic operator (ECK)

[Elastic Cloud on Kubernetes](https://www.elastic.co/guide/en/cloud-on-k8s/current/index.html) is Elastic's supported way to run the stack on Kubernetes. You need a cluster (for example [kind](https://kind.sigs.k8s.io/)) with about 4 GB of free memory.

```bash
helm repo add elastic https://helm.elastic.co
helm install elastic-operator elastic/eck-operator -n elastic-system --create-namespace --wait
kubectl apply -f installation/eck/elastic-stack.yaml
kubectl get elasticsearch,kibana --watch   # wait until HEALTH is green
```

Log in to Kibana as `elastic` with the generated password:

```bash
kubectl get secret demo-es-elastic-user -o go-template='{{.data.elastic | base64decode}}'
kubectl port-forward service/demo-kb-http 5601
```

Open https://localhost:5601 (the certificate is self-signed).

The scripts in [installation/helm](https://github.com/tungbq/devops-basics/tree/main/topics/elk/basics/helloworld/installation/helm) use Elastic's older Helm charts, which are no longer developed.

# Practice with ELK

- Install ELK, via [docker-compose](https://github.com/tungbq/devops-basics/tree/main/topics/elk/basics/helloworld/installation/docker-compose)
- Ingest metrics, via [metric-beat](./metric-beat/)
- Explore the data via Kibana, via http://localhost:5601
