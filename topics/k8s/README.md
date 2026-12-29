# Kubernetes

Kubernetes keeps your containers running on many servers. You say what you want, and it works until that is true, also after a crash at night.

<!-- tested -->

## In short

You do not tell Kubernetes "start this container on server 3". You hand it a description: three copies of version 1.4, reachable under this name, with this much memory. Controllers compare the description with reality all the time and repair the difference. A server dies? The copies start somewhere else. This loop is the idea behind everything in Kubernetes.

K8s is short for Kubernetes: K, eight letters, s.

```mermaid
flowchart TB
  U[kubectl] --> API[API server]
  subgraph Control plane
    API --- E[(etcd)]
    S[Scheduler] --- API
    C[Controllers] --- API
  end
  subgraph Worker node
    K[kubelet] --> Po[Pods]
    P[kube-proxy] --- Po
  end
  API --- K
```

| Word | Meaning |
| :-- | :-- |
| **Pod** | One running copy of your app, with one or more containers |
| **Deployment** | Keeps the right number of Pods, and replaces them step by step for a new version |
| **Service** | One fixed name and address for Pods that come and go |
| **Ingress, Gateway** | The way in from the internet, with host names and HTTPS |
| **ConfigMap, Secret** | Settings and passwords, kept outside the image |
| **Namespace** | A separate room in the cluster, for a team or an environment |
| **Node** | One server. The **kubelet** on it starts the Pods |

## Try it

You need `kubectl` and a throwaway cluster. [kind](https://kind.sigs.k8s.io/docs/user/quick-start/#installation) creates one inside Docker: `kind create cluster`.

```bash
kubectl create namespace k8s-lesson
kubectl -n k8s-lesson create deployment web --image nginx:1.29-alpine --replicas 2
kubectl -n k8s-lesson expose deployment web --port 80
kubectl -n k8s-lesson rollout status deployment/web --timeout 180s
kubectl -n k8s-lesson get deployment,pods,service
```

Visit it from inside the cluster, by its name:

```bash
kubectl -n k8s-lesson run visitor --image busybox:1.37 --restart Never --rm -i --quiet -- wget -qO- http://web | grep '<title>'
```

```text
<title>Welcome to nginx!</title>
```

Now delete all Pods, and look again a moment later:

```bash
kubectl -n k8s-lesson delete pods -l app=web
kubectl -n k8s-lesson rollout status deployment/web --timeout 120s
kubectl -n k8s-lesson get pods
```

There are two new ones. You did not start them. You only said "two" before.

Clean up:

```bash
kubectl delete namespace k8s-lesson
```

## Commands for every day

```sh
kubectl config current-context         # which cluster am I talking to? look before you delete
kubectl get pods -A                    # everything that runs, in all namespaces
kubectl describe pod NAME              # why does it not start? read the events at the end
kubectl logs NAME --previous           # what did it say before it crashed?
kubectl get events --sort-by .lastTimestamp
kubectl rollout undo deployment/NAME   # back to the version before
kubectl explain deployment.spec        # help for every field
kubectl diff -f app.yaml               # what would change?
```

## Read the error

| Status | Usual reason | Look at |
| :-- | :-- | :-- |
| `ImagePullBackOff` | Wrong image name, or no permission to download it | `kubectl describe pod` |
| `CrashLoopBackOff` | The app starts and stops again: a missing setting, a wrong command | `kubectl logs --previous` |
| `Pending` | No node has enough free memory or CPU, or a disk is missing | `kubectl describe pod` |
| `OOMKilled` | The app needed more memory than its limit | The limit, and [this lab](../../labs/docker-exit-code-137/README.md) |
| Runs, but `0/1` ready | The readiness probe fails | The probe, and the logs |
| Runs, but nobody can reach it | The labels of the Service do not match the Pods | [This lab](../../labs/kubernetes-service-no-endpoints/README.md) |

## Mistakes that hurt

| Mistake | What happens | Better |
| :-- | :-- | :-- |
| No memory request | Kubernetes puts too much on one node, and Pods are thrown out | Set requests for every container |
| No readiness probe | Visitors reach an app that is still starting | A probe that is only green when the app can really work |
| A liveness probe that checks the database | The database is slow, and Kubernetes restarts all your apps | Liveness asks only: is this process alive? |
| Changes by hand with `kubectl edit` | Nobody knows why it is different, and the next release removes it | Keep the YAML in Git |
| Believing that a Secret is encrypted | It is only encoded. Who may read it can read the password | Limit access, or use [Vault](../vault/README.md) |

## Is Kubernetes the right tool?

Not always. It has a price: updates, security, and people who know it. One app on one server is easier with [Docker Compose](../docker/README.md). A service like Azure Container Apps, Google Cloud Run or AWS Fargate runs containers without a cluster of your own. Kubernetes pays off with many services, several teams, or strong needs for uptime.

## Learn more

- **Do it with a real app:** [step 5 of the learning path](../../getting-started/05-kubernetes.md)
- **Exercises with solutions:** [deploy, scale, roll back, fix a crash](./practice/README.md)
- **Repair something broken:** [a Service that does not answer](../../labs/kubernetes-service-no-endpoints/README.md), [Pods that restart again and again](../../labs/kubernetes-liveness-probe-restarts/README.md)
- **More examples:** [hello world](./basics/helloworld/), [advanced](./advanced/), [K8sHub](https://github.com/tungbq/K8sHub)
- **Next tools:** [Helm](../helm/README.md), [Argo CD](../argocd/README.md), [Istio](../istio/README.md)
- **Official:** [tutorials](https://kubernetes.io/docs/tutorials/kubernetes-basics/), [kubectl quick reference](https://kubernetes.io/docs/reference/kubectl/quick-reference/), [a cluster for real use](https://kubernetes.io/docs/setup/production-environment/)
- **Books:** _Kubernetes: Up and Running_ by Brendan Burns, Joe Beda, Kelsey Hightower and Lachlan Evenson (O'Reilly). _Kubernetes in Action_ by Marko Lukša (Manning)
