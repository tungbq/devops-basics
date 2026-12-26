# Architecture Center

## 1. AWS Architecture Center

- Architecture Center: https://aws.amazon.com/architecture
- AWS official youtube channel: [This is my architecture series](https://youtube.com/playlist?list=PLhr1KZpdzukdeX8mQ2qO73bg6UKQHYsHb&si=ztggdByRdqW9tKvl)

### How it fits together

Reference architectures share the same layers, whatever the cloud.

```mermaid
flowchart TB
  U[Users] --> E[Edge: DNS, CDN, WAF] --> L[Load balancer] --> C[Compute] --> D[(Data)]
  C --> Q[Queue] --> W[Workers] --> D
  O[Observability, identity, automation] -.- C
```

## 2. Azure Architecture Center

- Architecture Center: https://learn.microsoft.com/en-us/azure/architecture/
- Browse Architecture Center: https://learn.microsoft.com/en-us/azure/architecture/browse/

## 3. Trunk Based Development

A source-control branching model, where developers collaborate on code in a single branch called ‘trunk’ \*, resist any pressure to create other long-lived development branches by employing documented techniques. They therefore avoid merge hell, do not break the build, and live happily ever after.

- https://trunkbaseddevelopment.com/

## 4. Deployment

- Deployment Choice: Code Promotion vs Artifact Promotion: https://hackernoon.com/deployment-choice-code-promotion-vs-artifact-promotion

## 5. Versioning

- Kubernetes Release Versioning: https://kubernetes.io/releases/version-skew-policy/
- Semantic Versioning 2.0.0: https://semver.org/
