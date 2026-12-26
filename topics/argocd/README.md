## 1. What is ArgoCD?

- https://argo-cd.readthedocs.io/en/stable/#what-is-argo-cd

### Overview

Argo CD is a declarative, GitOps continuous delivery tool for Kubernetes.

### ArgoCD Architecture

![argocd_architecture](https://argo-cd.readthedocs.io/en/stable/assets/argocd_architecture.png)

### How it fits together

GitOps: the cluster pulls its desired state from Git.

```mermaid
flowchart LR
  Dev[Developer] -- merge --> G[(Git repo: manifests)]
  A[Argo CD] -- watches --> G
  A -- sync --> K[Kubernetes cluster]
  K -- live state --> A
  A -- drift --> N[OutOfSync alert or self-heal]
```

### Official website documentation of docker

- Access the complete [official ArgoCD repo](https://github.com/argoproj/argo-cd) for detailed information and references.

## 2. Prerequisites

- Familiarity with containerization concepts and basic Linux command-line usage would be beneficial for understanding ArgoCD.

## 3. Installation

### How to install ArgoCD?

- Follow the steps outlined in the [ArgoCD installation documentation](https://argo-cd.readthedocs.io/en/stable/operator-manual/installation/) for both local development and production environments.

## 4. Basics of ArgoCD

### Getting started with ArgoCD

- Refer to the [official ArgoCD getting started documentation](https://argo-cd.readthedocs.io/en/stable/getting_started/) for a comprehensive introduction.

### ArgoCD Hello World

- Run the [basic/](./basics/install_argocd.sh) script to execute a simple ArgoCD "Hello World" demonstration.

## 5. Beyond the Basics

### Hands-On Example

- Explore a practical hands-on example in the [argocd-example-apps repo](https://github.com/argoproj/argocd-example-apps) to quickly start using ArgoCD.

## 6. More

### ArgoCD Cheatsheet

- [commands/argocd](https://argo-cd.readthedocs.io/en/stable/user-guide/commands/argocd/)

### Recommended Books

- _Argo CD: Up and Running_ by Andrew Block and Christian Hernandez (O'Reilly).
- _GitOps and Kubernetes_ by Billy Yuen, Alexander Matyushentsev, Todd Ekenstam and Jesse Suen (Manning).
