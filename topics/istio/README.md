## 1. What is Istio?

### What is a Service Mesh?

- A service mesh is a dedicated infrastructure layer that you can add to your applications. It allows you to transparently add capabilities like observability, traffic management, and security, without adding them to your own code
- Source: [what-is-a-service-mesh](https://istio.io/latest/about/service-mesh/#what-is-a-service-mesh)

### Overview

- Istio is a service mesh
- Istio extends Kubernetes to establish a programmable, application-aware network using the powerful Envoy service proxy.
- Working with both Kubernetes and traditional workloads, Istio brings standard, universal traffic management, telemetry, and security to complex deployments.

### Istio Architecture

![istio-architecture](https://istio.io/latest/docs/ops/deployment/architecture/arch.svg)
(Source image: https://istio.io/latest/docs/ops/deployment/architecture/)

### How it fits together

A service mesh: proxies handle traffic between services, a control plane configures them.

```mermaid
flowchart LR
  I[istiod control plane] -. config and certificates .-> P1
  I -. config and certificates .-> P2
  G[Ingress gateway] --> P1[Proxy + service A]
  P1 -- mTLS --> P2[Proxy + service B]
```

### Official website documentation of Istio

- Visit https://istio.io/latest/

## 2. Installation

### How to install Istio?

- https://istio.io/latest/docs/setup/install/

## 3. Basics of Istio

### Getting started with Istio

- https://istio.io/latest/docs/setup/getting-started/

## 4. Beyond the Basics

### Exploring Advanced Examples

Install the [Bookinfo sample application](https://istio.io/latest/docs/examples/bookinfo/), then try these tasks on it:

- [Traffic shifting](https://istio.io/latest/docs/tasks/traffic-management/traffic-shifting/): send a percentage of requests to a new version
- [Fault injection](https://istio.io/latest/docs/tasks/traffic-management/fault-injection/): add delays and errors to test resilience
- [Circuit breaking](https://istio.io/latest/docs/tasks/traffic-management/circuit-breaking/): stop calling an overloaded service
- [Mutual TLS migration](https://istio.io/latest/docs/tasks/security/authentication/mtls-migration/): encrypt traffic between services
- [Distributed tracing](https://istio.io/latest/docs/tasks/observability/distributed-tracing/): follow one request across services

## 5. More...

### Istio cheatsheet

- https://istio.io/latest/docs/reference/commands/

### Istio with Azure

- https://github.com/Azure-Samples/aks-istio-addon-bicep
- https://learn.microsoft.com/en-us/azure/aks/istio-about

### Google Cloud Platform Istio Demo

- [service-mesh-istio](https://github.com/GoogleCloudPlatform/microservices-demo/blob/main/kustomize/components/service-mesh-istio/README.md)

### Recommended Books

- _Istio in Action_ by Christian E. Posta and Rinor Maloku (Manning).
- _Istio: Up and Running_ by Lee Calcote and Zack Butcher (O'Reilly).
