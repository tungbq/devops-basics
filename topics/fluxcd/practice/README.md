# FluxCD practice

Sync a Git repository, see drift corrected, override settings and debug a broken source.

**You need:** `kubectl`, internet access and a throwaway cluster, for example [kind](https://kind.sigs.k8s.io/). The `flux` CLI is optional.

```bash
kubectl apply --server-side -f https://github.com/fluxcd/flux2/releases/latest/download/install.yaml >/dev/null
kubectl -n flux-system wait deployment --all --for=condition=Available --timeout=300s
kubectl create namespace podinfo
```

## Exercise 1: Add a Git source (beginner)

Tell Flux to watch the `master` branch of `stefanprodan/podinfo`.

<details markdown="1">
<summary>Solution</summary>

```bash
kubectl apply -f - <<'YAML'
apiVersion: source.toolkit.fluxcd.io/v1
kind: GitRepository
metadata:
  name: podinfo
  namespace: flux-system
spec:
  interval: 1m
  url: https://github.com/stefanprodan/podinfo
  ref:
    branch: master
YAML
```

</details>

**Check:**

```bash
kubectl -n flux-system wait gitrepository/podinfo --for=condition=Ready --timeout=180s
```

## Exercise 2: Apply a folder (beginner)

Deploy the repository's `kustomize` folder into the namespace `podinfo`.

<details markdown="1">
<summary>Solution</summary>

```bash
kubectl apply -f - <<'YAML'
apiVersion: kustomize.toolkit.fluxcd.io/v1
kind: Kustomization
metadata:
  name: podinfo
  namespace: flux-system
spec:
  interval: 30s
  path: ./kustomize
  prune: true
  wait: true
  targetNamespace: podinfo
  sourceRef:
    kind: GitRepository
    name: podinfo
YAML
```

</details>

**Check:**

```bash
kubectl -n flux-system wait kustomization/podinfo --for=condition=Ready --timeout=300s
kubectl -n podinfo get deployment podinfo
```

## Exercise 3: Drift correction (intermediate)

Delete the deployment by hand and watch Flux bring it back.

<details markdown="1">
<summary>Solution</summary>

Flux reapplies on its interval. The annotation asks it to do so now.

```bash
kubectl -n podinfo delete deployment podinfo
kubectl -n flux-system annotate --overwrite kustomization/podinfo reconcile.fluxcd.io/requestedAt="$(date +%s)"
```

</details>

**Check:**

```bash
kubectl -n podinfo wait --for=create deployment/podinfo --timeout=180s
```

## Exercise 4: Add metadata without forking (intermediate)

Add the label `owner: practice` to the deployment from the Flux side.

<details markdown="1">
<summary>Solution</summary>

```bash
kubectl -n flux-system patch kustomization podinfo --type merge \
  -p '{"spec":{"commonMetadata":{"labels":{"owner":"practice"}}}}'
```

</details>

**Check:**

```bash
kubectl -n podinfo wait deployment/podinfo --for=jsonpath='{.metadata.labels.owner}'=practice --timeout=180s
```

## Exercise 5: Break it, then diagnose it (advanced)

Point the source at a branch that does not exist, find the error, and fix it.

<details markdown="1">
<summary>Solution</summary>

```bash
kubectl -n flux-system patch gitrepository podinfo --type merge -p '{"spec":{"ref":{"branch":"does-not-exist"}}}'
kubectl -n flux-system wait gitrepository/podinfo --for=condition=Ready=false --timeout=120s
kubectl -n flux-system get gitrepository podinfo -o jsonpath='{.status.conditions[?(@.type=="Ready")].message}{"\n"}'
kubectl -n flux-system patch gitrepository podinfo --type merge -p '{"spec":{"ref":{"branch":"master"}}}'
```

</details>

**Check:**

```bash
kubectl -n flux-system wait gitrepository/podinfo --for=condition=Ready --timeout=180s
```

## Clean up

```bash
kubectl -n flux-system delete kustomization podinfo
kubectl delete -f https://github.com/fluxcd/flux2/releases/latest/download/install.yaml >/dev/null
kubectl delete namespace podinfo --ignore-not-found
```

## Go further

- Fork `podinfo`, point the source at your fork and push a change.
- [Flux guides](https://fluxcd.io/flux/guides/)
- [Flux and Argo CD compared](https://fluxcd.io/docs/faq/#flux-vs-argo-cd)
