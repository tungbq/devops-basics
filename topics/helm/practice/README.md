# Helm practice

Build your own chart, then install, upgrade, roll back and test it.

**You need:** `helm`, `kubectl` and a throwaway cluster, for example [kind](https://kind.sigs.k8s.io/).

```bash
mkdir -p /tmp/helm-practice && cd /tmp/helm-practice
kubectl create namespace helm-practice
```

## Exercise 1: Create and install a chart (beginner)

Create a chart called `hello` and install it as release `demo`.

<details markdown="1">
<summary>Solution</summary>

```bash
helm create hello
helm install demo ./hello -n helm-practice --wait --timeout 3m
```

</details>

**Check:**

```bash
helm status demo -n helm-practice | grep -q 'STATUS: deployed'
```

## Exercise 2: Override values (beginner)

Upgrade the release to two replicas using a values file.

<details markdown="1">
<summary>Solution</summary>

```bash
echo 'replicaCount: 2' > prod.yaml
helm upgrade demo ./hello -n helm-practice -f prod.yaml --wait --timeout 3m
```

</details>

**Check:**

```bash
test "$(kubectl get deployment demo-hello -n helm-practice -o jsonpath='{.status.readyReplicas}')" = 2
```

## Exercise 3: Add a template (intermediate)

Add a ConfigMap whose message comes from `values.yaml`, and make rendering fail when the message is empty.

<details markdown="1">
<summary>Solution</summary>

```bash
cat > hello/templates/message.yaml <<'YAML'
apiVersion: v1
kind: ConfigMap
metadata:
  name: {{ include "hello.fullname" . }}-message
data:
  message: {{ required "message is required" .Values.message | quote }}
YAML
echo 'message: "hello from helm"' >> hello/values.yaml
helm upgrade demo ./hello -n helm-practice -f prod.yaml --wait --timeout 3m
```

</details>

**Check:**

```bash
test "$(kubectl get configmap demo-hello-message -n helm-practice -o jsonpath='{.data.message}')" = "hello from helm"
! helm template demo ./hello --set message= >/dev/null 2>&1
```

## Exercise 4: Recover from a failed upgrade (intermediate)

Upgrade with an image tag that does not exist, and let Helm undo it by itself.

<details markdown="1">
<summary>Solution</summary>

`--atomic` rolls back a failed upgrade. Helm 4 renames it to `--rollback-on-failure`.

```bash
helm upgrade demo ./hello -n helm-practice -f prod.yaml --set image.tag=does-not-exist --atomic --timeout 40s || true
helm history demo -n helm-practice
```

</details>

**Check:** the release is healthy again.

```bash
helm status demo -n helm-practice | grep -q 'STATUS: deployed'
! kubectl get deployment demo-hello -n helm-practice -o jsonpath='{.spec.template.spec.containers[0].image}' | grep -q does-not-exist
```

## Exercise 5: Lint, package and test (advanced)

Check the chart, package it, and run its built-in test against the live release.

<details markdown="1">
<summary>Solution</summary>

```bash
helm lint ./hello
helm package ./hello
helm test demo -n helm-practice
```

</details>

**Check:**

```bash
test -f hello-0.1.0.tgz
```

## Clean up

```bash
helm uninstall demo -n helm-practice
kubectl delete namespace helm-practice
cd /tmp && rm -rf /tmp/helm-practice
```

## Go further

- Charts in this repo: [advanced/](https://github.com/tungbq/devops-basics/tree/main/topics/helm/advanced)
- [Chart template guide](https://helm.sh/docs/chart_template_guide/getting_started/)
- [A large real-world chart: Jenkins](https://github.com/jenkinsci/helm-charts)
