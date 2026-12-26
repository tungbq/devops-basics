# Docs

- https://www.nginx.com/blog/deploying-microservices/

## 1. Microservices Demo

- Check out [GoogleCloudPlatform/microservices-demo](https://github.com/GoogleCloudPlatform/microservices-demo)
- Also check out [Azure-Samples/aks-store-demo](https://github.com/Azure-Samples/aks-store-demo/tree/main)

### How it fits together

Small services with their own data, reached through a gateway and a queue.

```mermaid
flowchart LR
  U[Client] --> G[API gateway]
  G --> A[Orders service] --> DA[(Orders DB)]
  G --> B[Users service] --> DB[(Users DB)]
  A -- event --> Q[Message queue] --> N[Notification service]
```

## 2. Microservices architecture design (by Azure)

- Microservices architecture design: https://learn.microsoft.com/en-us/azure/architecture/microservices/
- aks-microservices: [aks-microservices](https://learn.microsoft.com/en-us/azure/architecture/reference-architectures/containers/aks-microservices/aks-microservices)
- https://dotnet.microsoft.com/en-us/learn/aspnet/microservices-architecture

## 3. Hands-on

### Basics

- Checkout [basics](./basics/) content
