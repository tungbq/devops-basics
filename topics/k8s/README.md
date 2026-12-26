## 1. What is Kubernetes

### Overview

- Kubernetes, also known as K8s, is an open-source system for automating deployment, scaling, and management of containerized applications.

### Kubernetes Architecture

![k8s-architecture](https://d33wubrfki0l68.cloudfront.net/2475489eaf20163ec0f54ddc1d92aa8d4c87c96b/e7c81/images/docs/components-of-kubernetes.svg)
(Source provided by https://kubernetes.io/docs/concepts/overview/components/)

### How it fits together

You declare the state you want; the control plane makes the nodes match it.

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

### Official website documentation of Kubernetes

- Visit https://kubernetes.io/

## 2. Installation

### How to install Kubernetes?

- Dev/Local environment: https://kubernetes.io/docs/tasks/tools/#kubectl
- Production environment: https://kubernetes.io/docs/setup/production-environment
- Create your own cluster on AWS: https://github.com/tungbq/devops-project/tree/main/projects/create-k8s-cluster-aws-ec2
- Deploy a Production Ready Kubernetes Cluster: https://github.com/kubernetes-sigs/kubespray

### K8s cluster setup tool

- [kubeadm](https://kubernetes.io/docs/setup/production-environment/tools/kubeadm/)
- [kOps](https://kops.sigs.k8s.io/)

## 3. Basics of Kubernetes

### Getting started with Kubernetes

- https://kubernetes.io/docs/tutorials/kubernetes-basics/
- https://spacelift.io/blog/kubernetes-tutorial

### K8s Helloword ⭐

- Run [k8s-helloworld.sh](./basics/helloworld/k8s-helloworld.sh)
- Cleanup [k8s-helloworld-cleanup.sh](./basics/helloworld/k8s-helloworld-cleanup.sh) after demo comple

## 4. Beyond the Basics

### Exploring Advanced Examples

- Checkout [advanced](https://github.com/tungbq/devops-basics/tree/main/topics/k8s/advanced)

### Kubernetes basics tutorial

- Visit: https://kubernetes.io/docs/tutorials/kubernetes-basics/

### K8sHub

- Visit: https://github.com/tungbq/K8sHub

## 5. More

### Kubernetes cheatsheet

- https://kubernetes.io/docs/reference/kubectl/cheatsheet/

### Kubernetes Learning Path

- https://github.com/techiescamp/kubernetes-learning-path

### Azure Kubernetes Service (AKS)

- [azure/aks](https://learn.microsoft.com/en-us/azure/aks/)
- [aks-cicd-azure-pipelines](https://learn.microsoft.com/en-us/azure/architecture/guide/aks/aks-cicd-azure-pipelines)

### Recommended Books

- _Kubernetes: Up and Running_ by Brendan Burns, Joe Beda, Kelsey Hightower and Lachlan Evenson (O'Reilly).
- _Kubernetes in Action_ by Marko Lukša (Manning).
