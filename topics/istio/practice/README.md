# Istio practice

Join workloads to the mesh, enforce mTLS, split traffic and inject a fault.

**You need:** `helm`, `kubectl` and a throwaway cluster with about 4 GB of memory, for example [kind](https://kind.sigs.k8s.io/).

```bash
helm repo add istio https://blob.istio.io/istio-release/charts >/dev/null
helm repo update istio >/dev/null
helm install istio-base istio/base -n istio-system --create-namespace --wait >/dev/null
helm install istiod istio/istiod -n istio-system --wait --timeout 5m >/dev/null
kubectl create namespace mesh
```

## Exercise 1: Inject sidecars (beginner)

Make every new Pod in `mesh` join the mesh, then deploy two versions of a service and a client.

<details markdown="1">
<summary>Solution</summary>

```bash
kubectl label namespace mesh istio-injection=enabled
for v in v1 v2; do
  kubectl apply -n mesh -f - <<YAML
apiVersion: apps/v1
kind: Deployment
metadata:
  name: echo-$v
spec:
  selector:
    matchLabels: {service: echo, version: $v}
  template:
    metadata:
      labels: {service: echo, version: $v}
    spec:
      containers:
        - name: echo
          image: hashicorp/http-echo
          args: ["-listen=:5678", "-text=$v"]
YAML
done
kubectl apply -n mesh -f - <<'YAML'
apiVersion: v1
kind: Service
metadata:
  name: echo
spec:
  selector:
    service: echo
  ports:
    - name: http
      port: 80
      targetPort: 5678
YAML
kubectl -n mesh run client --image=curlimages/curl --restart=Never -- sleep 3600
kubectl -n mesh rollout status deployment/echo-v1 --timeout=240s
kubectl -n mesh rollout status deployment/echo-v2 --timeout=240s
kubectl -n mesh wait pod/client --for=condition=Ready --timeout=240s
body() { kubectl -n mesh exec client -c client -- curl -s http://echo; echo; }
code() { kubectl -n mesh exec client -c client -- curl -s -o /dev/null -w '%{http_code}' http://echo; }
```

</details>

**Check:** the client Pod has the proxy next to it.

```bash
kubectl -n mesh get pod client -o jsonpath='{.spec.containers[*].name} {.spec.initContainers[*].name}' | grep istio-proxy
```

## Exercise 2: Require mTLS (beginner)

Refuse plain-text traffic to everything in `mesh`.

<details markdown="1">
<summary>Solution</summary>

```bash
kubectl apply -n mesh -f - <<'YAML'
apiVersion: security.istio.io/v1
kind: PeerAuthentication
metadata:
  name: default
spec:
  mtls:
    mode: STRICT
YAML
kubectl run outsider --image=curlimages/curl --restart=Never -- sleep 3600
kubectl wait pod/outsider --for=condition=Ready --timeout=120s
sleep 10
```

</details>

**Check:** mesh traffic works, traffic from outside the mesh fails.

```bash
body | grep -E '^v[12]'
! kubectl exec outsider -- curl -sf -m 5 http://echo.mesh
```

## Exercise 3: Send everything to v1 (intermediate)

Declare the two versions as subsets and route all requests to `v1`.

<details markdown="1">
<summary>Solution</summary>

```bash
kubectl apply -n mesh -f - <<'YAML'
apiVersion: networking.istio.io/v1
kind: DestinationRule
metadata:
  name: echo
spec:
  host: echo
  subsets:
    - name: v1
      labels: {version: v1}
    - name: v2
      labels: {version: v2}
---
apiVersion: networking.istio.io/v1
kind: VirtualService
metadata:
  name: echo
spec:
  hosts: [echo]
  http:
    - route:
        - destination: {host: echo, subset: v1}
YAML
sleep 8
```

</details>

**Check:**

```bash
for i in 1 2 3 4 5 6; do body; done | grep -v '^$' > hits
! grep v2 hits
```

## Exercise 4: Canary release (intermediate)

Move half of the traffic to `v2`.

<details markdown="1">
<summary>Solution</summary>

```bash
kubectl -n mesh patch virtualservice echo --type merge -p \
  '{"spec":{"http":[{"route":[{"destination":{"host":"echo","subset":"v1"},"weight":50},{"destination":{"host":"echo","subset":"v2"},"weight":50}]}]}}'
sleep 8
```

</details>

**Check:** both versions answer.

```bash
for i in $(seq 1 20); do body; done > hits
grep v1 hits && grep v2 hits
```

## Exercise 5: Inject a fault (advanced)

Make every request fail with `503` to see how a caller copes, without touching the application.

<details markdown="1">
<summary>Solution</summary>

```bash
kubectl -n mesh patch virtualservice echo --type merge -p \
  '{"spec":{"http":[{"fault":{"abort":{"httpStatus":503,"percentage":{"value":100}}},"route":[{"destination":{"host":"echo","subset":"v1"}}]}]}}'
sleep 8
```

</details>

**Check:**

```bash
test "$(code)" = 503
```

## Clean up

```bash
kubectl delete pod outsider
kubectl delete namespace mesh
helm uninstall istiod istio-base -n istio-system
kubectl delete namespace istio-system
rm -f hits
```

## Go further

- [Bookinfo sample application](https://istio.io/latest/docs/examples/bookinfo/)
- [Istio add-on for Azure Kubernetes Service](https://learn.microsoft.com/en-us/azure/aks/istio-deploy-addon)
