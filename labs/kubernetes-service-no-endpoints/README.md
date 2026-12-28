# Kubernetes Service does not answer, but the Pods are running

The shop runs in Kubernetes. Both Pods are `Running` and `Ready`. The client still cannot reach the shop through its Service.

**Level:** beginner. **You need:** Docker, [kind](https://kind.sigs.k8s.io/) and kubectl.

## Start

```bash
./labs/lab.sh start kubernetes-service-no-endpoints
```

The lab makes its own cluster, `devops-labs`, and does not touch your kubectl settings. Run the two commands that `start` prints, then:

```text
$ kubectl get pods
NAME                    READY   STATUS    RESTARTS   AGE
client                  1/1     Running   0          20s
shop-6c5d8b7f4d-7xkqz   1/1     Running   0          20s
shop-6c5d8b7f4d-m2wtp   1/1     Running   0          20s

$ kubectl exec client -- wget -qO- -T 3 http://shop
wget: can't connect to remote host (10.96.41.7): Connection refused
```

## Your task

Make the last command answer `The shop is open`. **There are two mistakes.** Change the Service, not the Pods, for example with `kubectl edit service shop`.

When you think it is fixed, go back to the main folder of the repository and run:

```bash
./labs/lab.sh check kubernetes-service-no-endpoints
```

## Hints

<details markdown="1">
<summary>Hint 1</summary>

A Service sends requests to the Pods that match its selector. Which Pods did it find?

```bash
kubectl get endpointslices -l kubernetes.io/service-name=shop
kubectl get service shop -o jsonpath='{.spec.selector}'
kubectl get pods --show-labels
```

</details>

<details markdown="1">
<summary>Hint 2</summary>

The Service has endpoints now, but the answer is still `Connection refused`? Compare the port in the endpoints with the port the shop listens on:

```bash
kubectl exec deployment/shop -- netstat -ltn
```

</details>

## Solution

<details markdown="1">
<summary>Show the cause and the fix</summary>

### Cause

1. The Service looks for Pods with the label `app: webshop`. The Pods have `app: shop`, so it finds none
2. The Service sends requests to port 80 of the Pods (`targetPort`). The shop listens on 8080

Kubernetes accepts both without a warning, because a Service may exist before its Pods.

### Fix

```yaml
spec:
  selector:
    app: shop
  ports:
    - port: 80
      targetPort: 8080
```

To let the lab apply this fix for you: `./labs/lab.sh solve kubernetes-service-no-endpoints`

### How to avoid it

- Give the container port a name, such as `http`, and use `targetPort: http`. Then the number is written in one place
- With Helm or Kustomize, let one value fill in both the labels and the selector
- After a deployment, send a request through the Service. A `Running` Pod does not prove that anyone can reach it

</details>

## Clean up

```bash
./labs/lab.sh stop kubernetes-service-no-endpoints
```

Read more: [Debug Services](https://kubernetes.io/docs/tasks/debug/debug-application/debug-service/) · [Kubernetes topic](../../topics/k8s/README.md)
