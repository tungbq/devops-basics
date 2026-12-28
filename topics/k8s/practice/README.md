# Kubernetes practice

Deploy an app, expose it, configure it, update it safely and fix a broken one.

**You need:** `kubectl` and a throwaway cluster, for example [kind](https://kind.sigs.k8s.io/).

```bash
kubectl create namespace practice
kubectl config set-context --current --namespace=practice
```

## Exercise 1: Deploy and scale (beginner)

Create a Deployment `web` with three replicas of `nginx:1.27-alpine`.

<details markdown="1">
<summary>Solution</summary>

```bash
kubectl create deployment web --image=nginx:1.27-alpine --replicas=3
kubectl rollout status deployment/web --timeout=180s
```

</details>

**Check:**

```bash
test "$(kubectl get deployment web -o jsonpath='{.status.readyReplicas}')" = 3
```

## Exercise 2: Expose it inside the cluster (beginner)

Put a Service in front of `web` and call it by name from another Pod.

<details markdown="1">
<summary>Solution</summary>

```bash
kubectl expose deployment web --port=80
kubectl run client --image=busybox:1.36 --restart=Never -- sleep 3600
kubectl wait --for=condition=Ready pod/client --timeout=120s
```

</details>

**Check:**

```bash
sleep 3
kubectl exec client -- wget -qO- http://web | grep -qi 'welcome to nginx'
```

## Exercise 3: Configuration and secrets (intermediate)

Give the Pods a `GREETING` from a ConfigMap and an `API_TOKEN` from a Secret, without putting either in the image.

<details markdown="1">
<summary>Solution</summary>

```bash
kubectl create configmap web-config --from-literal=GREETING=hello
kubectl create secret generic web-secret --from-literal=API_TOKEN=not-a-real-token
kubectl set env deployment/web --from=configmap/web-config
kubectl set env deployment/web --from=secret/web-secret
kubectl rollout status deployment/web --timeout=180s
```

</details>

**Check:**

```bash
test "$(kubectl exec deployment/web -- printenv GREETING)" = hello
test "$(kubectl exec deployment/web -- printenv API_TOKEN)" = not-a-real-token
```

## Exercise 4: Bad release and rollback (intermediate)

Deploy the image tag `nginx:does-not-exist`, watch the rollout get stuck while old Pods keep serving, then roll back.

<details markdown="1">
<summary>Solution</summary>

```bash
kubectl set image deployment/web nginx=nginx:does-not-exist
kubectl rollout status deployment/web --timeout=20s || true
kubectl get pods
kubectl exec client -- wget -qO- http://web >/dev/null   # still serving
kubectl rollout undo deployment/web
kubectl rollout status deployment/web --timeout=180s
```

</details>

**Check:**

```bash
test "$(kubectl get deployment web -o jsonpath='{.spec.template.spec.containers[0].image}')" = nginx:1.27-alpine
```

## Exercise 5: Fix a crash loop (advanced)

Apply this Pod, find out why it restarts, and fix it.

```bash
kubectl apply -f - <<'YAML'
apiVersion: v1
kind: Pod
metadata:
  name: broken
spec:
  containers:
    - name: app
      image: busybox:1.36
      command: ["sh", "-c", "cat /config/app.conf && sleep 3600"]
YAML
```

<details markdown="1">
<summary>Solution</summary>

`kubectl logs` shows that `/config/app.conf` is missing. Provide it with a ConfigMap volume. Most Pod fields cannot change in place, so replace the Pod.

```bash
sleep 15
kubectl logs broken || true
echo 'mode=practice' > app.conf        # the trailing newline lets the log line appear
kubectl create configmap app-conf --from-file=app.conf
rm app.conf
kubectl delete pod broken
kubectl apply -f - <<'YAML'
apiVersion: v1
kind: Pod
metadata:
  name: broken
spec:
  containers:
    - name: app
      image: busybox:1.36
      command: ["sh", "-c", "cat /config/app.conf && sleep 3600"]
      volumeMounts:
        - name: config
          mountPath: /config
  volumes:
    - name: config
      configMap:
        name: app-conf
YAML
kubectl wait --for=condition=Ready pod/broken --timeout=120s
```

</details>

**Check:**

```bash
sleep 3
kubectl logs broken | grep -x 'mode=practice'
```

## Clean up

```bash
kubectl config set-context --current --namespace=default
kubectl delete namespace practice
```

## Go further

- [Guestbook with Redis](https://kubernetes.io/docs/tutorials/stateless-application/guestbook/)
- [WordPress and MySQL with persistent volumes](https://kubernetes.io/docs/tutorials/stateful-application/mysql-wordpress-persistent-volume/)
- [Microservices demo](https://github.com/GoogleCloudPlatform/microservices-demo)
- [K8sHub](https://github.com/tungbq/K8sHub)

## Next: repair something broken

Try the break-and-fix labs: [a Service that does not answer](../../../labs/kubernetes-service-no-endpoints/README.md) and [a Pod that keeps restarting](../../../labs/kubernetes-liveness-probe-restarts/README.md).
