## 1. What is Helm?

### Overview

- Helm is the package manager for Kubernetes

### Helm workflow

![helm_workflow](https://v2.helm.sh/img/chart-illustration.png)

### How it fits together

A chart plus values renders Kubernetes manifests, tracked as a release.

```mermaid
flowchart LR
  C[Chart templates] --> R[helm install or upgrade]
  V[values.yaml] --> R
  R --> M[Rendered manifests] --> K[Kubernetes]
  R --> H[(Release history)] -- rollback --> R
  Repo[(Chart repo or OCI)] --> C
```

### Official website documentation of Helm

- https://helm.sh/docs/

## 2. Prerequisites

- K8s, docker, linux

## 3. Installation

### How to install Helm?

- https://helm.sh/docs/intro/install/

## 4. Basics of Helm

### Helm quick start

- https://helm.sh/docs/intro/quickstart/

### Helm Hello World

- Check the [basic/](./basics/) directory to create a simple Helm demo.

## 5. Beyond the Basics

### Hands-On Example

- Check the [advanced/](https://github.com/tungbq/devops-basics/tree/main/topics/helm/advanced) directory for more Helm examples.

## 6. More...

### Helm cheatsheet

- https://helm.sh/docs/intro/cheatsheet/

### Recommended Books

- [Learning Helm](https://www.oreilly.com/library/view/learning-helm/9781492083641/) (Butcher, Farina, Dolitsky)
- [Managing Kubernetes Resources Using Helm](https://www.packtpub.com/en-us/product/managing-kubernetes-resources-using-helm-9781803242897) (Block, Dewey)
