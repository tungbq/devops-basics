# Step 5: Survive a crash with Kubernetes

One container on one computer is easy. But who starts it again when it crashes at night? **Kubernetes** does. You tell it what you want ("two copies of version 1.0.0"), and it keeps working until that is true.

## Create a small cluster

[kind](https://kind.sigs.k8s.io/) runs a real Kubernetes inside Docker. The ports connect your computer with the apps you will start in the next steps:

```bash
cd ~/devops-path
cat > cluster.yaml <<'YAML'
kind: Cluster
apiVersion: kind.x-k8s.io/v1alpha4
nodes:
  - role: control-plane
    extraPortMappings:
      - { containerPort: 30081, hostPort: 8081, listenAddress: 127.0.0.1 } # live app
      - { containerPort: 30082, hostPort: 8082, listenAddress: 127.0.0.1 } # test app
      - { containerPort: 30083, hostPort: 8083, listenAddress: 127.0.0.1 } # monitoring
YAML
export KUBECONFIG=~/devops-path/kubeconfig
kind create cluster --name devops-path --config cluster.yaml --wait 180s
echo kubeconfig >> .gitignore
kubectl get nodes
```

`KUBECONFIG` says which cluster `kubectl` talks to. **Run the `export` line again in every new terminal.** The file contains a key to your cluster, so it must not go into Git.

## Say what you want

```bash
docker build -q -t hello:1.0.0 --build-arg VERSION=1.0.0 .
kind load docker-image hello:1.0.0 --name devops-path

cat > k8s.yaml <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: hello
spec:
  replicas: 2
  selector:
    matchLabels: { app: hello }
  template:
    metadata:
      labels: { app: hello }
    spec:
      containers:
        - name: hello
          image: hello:1.0.0
          ports: [{ containerPort: 8080 }]
          readinessProbe: # send visitors only when this answers
            httpGet: { path: /health, port: 8080 }
            periodSeconds: 2
          livenessProbe: # start again when this stops answering
            httpGet: { path: /health, port: 8080 }
          resources:
            requests: { cpu: 10m, memory: 32Mi }
            limits: { memory: 64Mi }
---
apiVersion: v1
kind: Service
metadata:
  name: hello
spec:
  type: NodePort
  selector: { app: hello }
  ports: [{ port: 80, targetPort: 8080, nodePort: 30081 }]
YAML
kubectl apply -f k8s.yaml
kubectl rollout status deployment/hello --timeout 120s
curl --retry 10 --retry-delay 1 --retry-all-errors -fsS http://localhost:8081
```

```text
Hello from version 1.0.0
```

A new address needs a moment before it works, so `curl` tries a few times.

| Word | Meaning |
| :-- | :-- |
| **Pod** | One running copy of your app |
| **Deployment** | Keeps the number of Pods you asked for, all with the version you asked for |
| **Service** | One fixed address in front of Pods that come and go. It finds them by the label `app: hello` |
| **Probe** | A question Kubernetes asks your app again and again: are you ready, are you alive? |

## Kill it

Look at the two Pods, then delete one, as if it had crashed:

```bash
kubectl get pods
kubectl delete "$(kubectl get pods -l app=hello -o name | head -1)"
kubectl get pods
```

There are two again, and one is only seconds old. You said "two", so Kubernetes made it true. Nobody had to be woken up.

**Check:** two Pods are ready, and the app answers.

```bash
kubectl rollout status deployment/hello --timeout 60s
test "$(kubectl get deployment hello -o jsonpath='{.status.readyReplicas}')" = 2
curl -fsS http://localhost:8081 | grep -q 'version 1.0.0'
git add .gitignore cluster.yaml k8s.yaml
git commit -m "feat: run two copies on Kubernetes"
```

## When something does not work

Go from the outside to the inside:

```bash
kubectl get pods                      # is it running? how often did it restart?
kubectl describe deployment hello     # what happened? read the events at the end
kubectl logs deployment/hello         # what does the app say?
kubectl get endpointslices            # does the Service find any Pods?
```

## What you learned

- You describe the result, and Kubernetes works towards it, again and again
- Pods come and go. Always talk to the Service
- Without probes, Kubernetes sends visitors to an app that is not ready

**Go deeper:** [Kubernetes topic](../topics/k8s/README.md) · Repair a real one: [the Pods run, but the Service does not answer](../labs/kubernetes-service-no-endpoints/README.md)

**Next:** [Step 6: Release](./06-release.md)
