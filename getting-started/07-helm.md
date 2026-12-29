# Step 7: Create a test and a live environment from one template

Real teams try a version in a **test** environment before it goes **live**. If you copy the YAML file for each environment, the copies soon differ, and "it worked in test" means nothing. **Helm** creates both from one template.

## Turn the YAML into a template

A Helm **chart** is a folder with templates and default values:

```bash
cd ~/devops-path && export KUBECONFIG=~/devops-path/kubeconfig
mkdir -p chart/templates
cat > chart/Chart.yaml <<'YAML'
apiVersion: v2
name: hello
description: The hello app
version: 1.0.0
YAML
cat > chart/values.yaml <<'YAML'
version: "" # which image to run, must be chosen for every release
replicas: 1
nodePort: 30082
YAML
cat > chart/templates/app.yaml <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: hello
spec:
  replicas: {{ .Values.replicas }}
  strategy:
    rollingUpdate: { maxUnavailable: 0, maxSurge: 1 }
  selector:
    matchLabels: { app: hello }
  template:
    metadata:
      labels: { app: hello }
      annotations: # used in the next step
        prometheus.io/scrape: "true"
        prometheus.io/port: "8080"
    spec:
      containers:
        - name: hello
          image: hello:{{ required "choose a version" .Values.version }}
          ports: [{ containerPort: 8080 }]
          readinessProbe:
            httpGet: { path: /health, port: 8080 }
            periodSeconds: 2
          livenessProbe:
            httpGet: { path: /health, port: 8080 }
          lifecycle:
            preStop: { sleep: { seconds: 5 } }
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
  ports: [{ port: 80, targetPort: 8080, nodePort: {{ .Values.nodePort }} }]
YAML
```

Everything in `{{ }}` is filled in by Helm. Only the **differences** between the environments get their own file:

```bash
cat > live.yaml <<'YAML'
replicas: 3
nodePort: 30081
YAML
helm template hello chart -f live.yaml --set version=1.1.0 | grep -E 'replicas|image|nodePort'
```

```text
  ports: [{ port: 80, targetPort: 8080, nodePort: 30081 }]
  replicas: 3
          image: hello:1.1.0
```

`helm template` shows the result without touching the cluster. Use it whenever you are not sure.

## Test first, then live

Remove what you created by hand in step 5. From now on, Helm manages it:

```bash
kubectl delete -f k8s.yaml
git rm -q k8s.yaml

helm upgrade --install hello chart -n test --create-namespace --set version=1.1.0 --wait --timeout 2m
curl --retry 10 --retry-delay 1 --retry-all-errors -fsS http://localhost:8082

helm upgrade --install hello chart -n live --create-namespace -f live.yaml --set version=1.1.0 --wait --timeout 2m
curl --retry 10 --retry-delay 1 --retry-all-errors -fsS http://localhost:8081
```

A **namespace** is a separate room in the cluster. Both rooms contain an app called `hello`, and they do not get in each other's way.

## A bad version stops in test

Version 1.2.0 is still broken. This time it goes to test first:

```bash
helm upgrade hello chart -n test --set version=1.2.0 --wait --timeout 25s || echo "Stopped in test"
helm rollback hello -n test --wait --timeout 2m
helm history hello -n test
```

The history shows what happened: revision 2 failed, revision 3 is the way back. Live was never touched.

**Check:** both environments run 1.1.0, live with three copies.

```bash
curl -fsS http://localhost:8082 | grep -q 'version 1.1.0'
curl -fsS http://localhost:8081 | grep -q 'version 1.1.0'
test "$(kubectl get deployment hello -n live -o jsonpath='{.status.readyReplicas}')" = 3
git add chart live.yaml
git commit -m "feat: create test and live from one chart"
```

## What you learned

- One template, and a small file with the differences for each environment
- The same image goes from test to live. Never create a new one in between
- `helm rollback` brings back the version **and** its settings

**Go deeper:** [Helm topic](../topics/helm/README.md) · Let Git do the releases: [Argo CD](../topics/argocd/README.md) · Create the cluster itself from code: [Terraform](../topics/terraform/README.md)

**Next:** [Step 8: Monitoring](./08-monitoring.md)
