# Kubernetes keeps restarting a Pod: Liveness probe failed

The shop loads its product list when it starts. The list has grown, and since the last release the shop never becomes available. On a laptop the same image works.

**Level:** intermediate. **You need:** Docker, [kind](https://kind.sigs.k8s.io/) and kubectl.

## Start

```bash
./labs/lab.sh start kubernetes-liveness-probe-restarts
```

The lab makes its own cluster, `devops-labs`, and does not touch your kubectl settings. Run the two commands that `start` prints, then:

```text
$ kubectl get pods
NAME                    READY   STATUS    RESTARTS      AGE
shop-7d9c6b5b8c-q4x2l   1/1     Running   2 (5s ago)    41s

$ kubectl logs deployment/shop
Loading products
```

## Your task

Let the shop start without a single restart, and **keep the liveness probe**: a shop that hangs must still be restarted. Change `labs/.work/kubernetes-liveness-probe-restarts/shop.yaml` and apply it:

```bash
kubectl apply -f labs/.work/kubernetes-liveness-probe-restarts/shop.yaml
```

When you think it is fixed, go back to the main folder of the repository and run:

```bash
./labs/lab.sh check kubernetes-liveness-probe-restarts
```

## Hints

<details markdown="1">
<summary>Hint 1</summary>

Who stops the container? Read the events at the end:

```bash
kubectl describe pod -l app=shop
```

</details>

<details markdown="1">
<summary>Hint 2</summary>

How long does the shop need to start, and after how many seconds does the probe give up? Add up `initialDelaySeconds`, `periodSeconds` and `failureThreshold`.

</details>

<details markdown="1">
<summary>Hint 3</summary>

Kubernetes has a separate probe for slow starts. The liveness probe waits until that one has succeeded.

</details>

## Solution

<details markdown="1">
<summary>Show the cause and the fix</summary>

### Cause

The shop needs 25 seconds to start. The liveness probe begins after 5 seconds and gives up after three failures, 3 seconds apart, so Kubernetes stops the container after about 11 seconds. It starts again, and never gets to the end.

### Fix

Add a startup probe next to the liveness probe. It allows up to 60 seconds, and the liveness probe only begins after it has succeeded:

```yaml
startupProbe:
  httpGet:
    path: /
    port: 8080
  periodSeconds: 3
  failureThreshold: 20
```

To let the lab apply this fix for you: `./labs/lab.sh solve kubernetes-liveness-probe-restarts`

### How to avoid it

- A higher `initialDelaySeconds` also works, but then every start waits that long, also a quick one
- A liveness probe must check only the app itself. If it checks the database too, one slow database restarts every Pod
- Add a readiness probe as well, so users reach a Pod only when it can answer

</details>

## Clean up

```bash
./labs/lab.sh stop kubernetes-liveness-probe-restarts
```

Read more: [Kubernetes probes](https://kubernetes.io/docs/concepts/configuration/liveness-readiness-startup-probes/) · [Kubernetes topic](../../topics/k8s/README.md)
