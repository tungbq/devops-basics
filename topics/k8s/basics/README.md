# Kubernetes basics

Deploy nginx to a cluster with a deployment and a service, using plain manifests and kubectl.

| Example | What it shows |
|---|---|
| [helloworld](https://github.com/tungbq/devops-basics/tree/main/topics/k8s/basics/helloworld) | A deployment and a service for nginx, with a script that applies both |
| [beginner](https://github.com/tungbq/devops-basics/tree/main/topics/k8s/basics/beginner) | More manifests to read and change: Gitea step by step, MySQL and nginx |
| [beginner/GOOD-READ.md](./beginner/GOOD-READ.md) | Articles worth reading |

```bash
# Needs a cluster, for example kind or minikube
cd topics/k8s/basics/helloworld
./k8s-helloworld.sh
```

Next: [advanced](../advanced/).
