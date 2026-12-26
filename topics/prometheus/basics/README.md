# Prometheus basics

[prometheus-helloworld.sh](./prometheus-helloworld.sh) installs Prometheus on a Kubernetes cluster with Helm and opens it on port 9080. [prometheus-helloworld-cleanup.sh](./prometheus-helloworld-cleanup.sh) removes it.

```bash
# Needs a cluster, for example kind or minikube
cd topics/prometheus/basics
./prometheus-helloworld.sh        # add "true" to clean up when it ends
```

Next: [advanced](../advanced/).
