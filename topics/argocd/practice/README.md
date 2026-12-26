# Argo CD practice

Deploy from Git, watch Argo CD repair drift, and manage applications declaratively.

**You need:** `kubectl`, internet access and a throwaway cluster, for example [kind](https://kind.sigs.k8s.io/).

```bash
kubectl create namespace argocd
kubectl apply -n argocd --server-side --force-conflicts \
  -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml >/dev/null
kubectl -n argocd rollout status statefulset/argocd-application-controller --timeout=300s
kubectl -n argocd rollout status deployment/argocd-repo-server --timeout=300s
# wait for a field of the Application to reach a value
await() { kubectl -n argocd wait application/guestbook --for=jsonpath="$1"="$2" --timeout=240s; }
```

## Exercise 1: Your first Application (beginner)

Declare an Application for the `guestbook` folder of `argoproj/argocd-example-apps`, deploying into the namespace `guestbook`.

<details markdown="1">
<summary>Solution</summary>

```bash
cat > app.yaml <<'YAML'
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata:
  name: guestbook
  namespace: argocd
spec:
  project: default
  source:
    repoURL: https://github.com/argoproj/argocd-example-apps.git
    targetRevision: HEAD
    path: guestbook
  destination:
    server: https://kubernetes.default.svc
    namespace: guestbook
  syncPolicy:
    syncOptions:
      - CreateNamespace=true
YAML
kubectl apply -f app.yaml
```

</details>

**Check:** without automated sync it is only reported as out of sync.

```bash
await '{.status.sync.status}' OutOfSync
```

## Exercise 2: Sync it (beginner)

Turn on automated sync and wait for the app to be healthy.

<details markdown="1">
<summary>Solution</summary>

```bash
kubectl -n argocd patch application guestbook --type merge -p '{"spec":{"syncPolicy":{"automated":{}}}}'
```

</details>

**Check:**

```bash
await '{.status.sync.status}' Synced
await '{.status.health.status}' Healthy
```

## Exercise 3: Self-healing (intermediate)

Someone scales the deployment by hand. Make Argo CD undo that.

<details markdown="1">
<summary>Solution</summary>

```bash
kubectl -n argocd patch application guestbook --type merge -p '{"spec":{"syncPolicy":{"automated":{"selfHeal":true}}}}'
kubectl -n guestbook scale deployment guestbook-ui --replicas=4
```

</details>

**Check:** the replica count returns to what Git says.

```bash
kubectl -n guestbook wait deployment/guestbook-ui --for=jsonpath='{.spec.replicas}'=1 --timeout=240s
```

## Exercise 4: Prune removed resources (intermediate)

Point the Application at the `helm-guestbook` folder, and let Argo CD delete what Git no longer declares.

<details markdown="1">
<summary>Solution</summary>

```bash
kubectl -n argocd patch application guestbook --type merge \
  -p '{"spec":{"source":{"path":"helm-guestbook"},"syncPolicy":{"automated":{"prune":true,"selfHeal":true}}}}'
```

</details>

**Check:** the chart's deployment appears and the old one is gone.

```bash
kubectl -n guestbook wait --for=create deployment/guestbook-helm-guestbook --timeout=240s
kubectl -n guestbook wait --for=delete deployment/guestbook-ui --timeout=240s
```

## Exercise 5: Override values from the Application (advanced)

Run two replicas of the Helm chart without editing the repository.

<details markdown="1">
<summary>Solution</summary>

```bash
kubectl -n argocd patch application guestbook --type merge \
  -p '{"spec":{"source":{"helm":{"parameters":[{"name":"replicaCount","value":"2"}]}}}}'
```

</details>

**Check:** Argo CD applied the new replica count. The sample image is built for x86 only, so on ARM machines its Pods do not start.

```bash
kubectl -n guestbook wait deployment/guestbook-helm-guestbook --for=jsonpath='{.spec.replicas}'=2 --timeout=240s
```

## Clean up

```bash
kubectl -n argocd delete application guestbook
kubectl delete namespace guestbook argocd
kubectl delete crd applications.argoproj.io applicationsets.argoproj.io appprojects.argoproj.io
rm -f app.yaml
```

## Go further

- [Example applications](https://github.com/argoproj/argocd-example-apps)
- [GitOps with Argo CD on Azure Arc](https://learn.microsoft.com/en-us/azure/azure-arc/kubernetes/tutorial-use-gitops-argocd)
