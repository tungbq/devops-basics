# Helm

Helm installs apps on Kubernetes from one package, with your own settings, and can go back to the version before.

<!-- tested -->

## In short

An app on Kubernetes is easily ten YAML files. For test and production you need them twice, with small differences. Helm turns the files into a **chart**: templates with gaps. You fill the gaps with **values**. Every installation is a **release** with a history, so a rollback is one command.

You also use Helm to install the work of others. Prometheus, Grafana, Argo CD and many more come as charts.

```mermaid
flowchart LR
  C[Chart: templates] --> R[helm upgrade --install]
  V[Your values] --> R
  R --> M[Kubernetes YAML] --> K[Cluster]
  R --> H[(Release history)] -- rollback --> R
```

| Word | Meaning |
| :-- | :-- |
| **Chart** | A folder with `Chart.yaml`, `values.yaml` and `templates/` |
| **Values** | Your settings. They replace the defaults in `values.yaml` |
| **Release** | One installation of a chart, with a name of its own |
| **Revision** | A version of a release. Every change adds one |

## Try it

You need `helm`, `kubectl` and a throwaway cluster, for example from [kind](https://kind.sigs.k8s.io/docs/user/quick-start/#installation): `kind create cluster`.

Create a chart. Helm fills it with a working example, a web server:

```bash
rm -rf /tmp/helm-lesson && mkdir /tmp/helm-lesson && cd /tmp/helm-lesson
helm create shop
helm upgrade --install shop ./shop -n helm-lesson --create-namespace --wait --timeout 3m
```

Look at the difference before you change something. `helm template` creates the YAML without touching the cluster:

```bash
helm template shop ./shop --set replicaCount=3 | grep 'replicas: 3'
helm upgrade shop ./shop -n helm-lesson --set replicaCount=3 --wait --timeout 3m
```

Now a bad release, with an image that does not exist. `--atomic` brings the old version back by itself:

```bash
helm upgrade shop ./shop -n helm-lesson --set image.tag=no-such-version --atomic --timeout 30s || echo "Failed, and went back"
helm history shop -n helm-lesson
kubectl -n helm-lesson get pods
```

The history shows the failed revision and the way back. Helm 4 calls the option `--rollback-on-failure`.

Clean up:

```bash
helm uninstall shop -n helm-lesson
kubectl delete namespace helm-lesson
```

## Commands for every day

```sh
helm list -A                              # what is installed, and in which version?
helm get values NAME -n NAMESPACE         # which settings did we choose?
helm get manifest NAME -n NAMESPACE       # which YAML is really in the cluster?
helm show values REPO/CHART               # what can I set?
helm lint ./chart                         # find mistakes in your own chart
helm rollback NAME REVISION -n NAMESPACE  # back to a revision
```

## Mistakes that hurt

| Mistake | What happens | Better |
| :-- | :-- | :-- |
| Installing without `--version` | Next month you get another version of the chart | Always write the version down |
| `--set` for many settings | Nobody knows later what was chosen | A values file in Git: `-f production.yaml` |
| Changing the cluster with `kubectl edit` | Your change and the next upgrade fight each other | Change the values, then upgrade |
| Passwords in the values | They are in Git, and in the release history in the cluster | A Secret from outside, for example with [Vault](../vault/README.md) |
| A template for every possible wish | A chart that nobody can read | Add a value when somebody needs it |

## Is Helm the right tool?

For apps of others, almost always. For one small app of your own, plain YAML or [Kustomize](https://kubernetes.io/docs/tasks/manage-kubernetes-objects/kustomization/) (part of `kubectl`) can be enough. When Git should decide what runs in the cluster, combine Helm with [Argo CD](../argocd/README.md) or [Flux](../fluxcd/README.md).

## Learn more

- **Do it with a real app:** [step 7 of the learning path](../../getting-started/07-helm.md)
- **Exercises with solutions:** [write a chart, recover from a failed upgrade, test and package it](./practice/README.md)
- **More examples:** [basics](./basics/README.md), [advanced, with Jenkins](./advanced/README.md)
- **Official:** [quickstart](https://helm.sh/docs/intro/quickstart/), [cheat sheet](https://helm.sh/docs/intro/cheatsheet/), [good charts](https://helm.sh/docs/chart_best_practices/)
- **Find charts:** [Artifact Hub](https://artifacthub.io/)
- **Book:** _Learning Helm_ by Matt Butcher, Matt Farina and Josh Dolitsky (O'Reilly)
