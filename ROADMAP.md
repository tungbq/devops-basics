# Roadmap

This document outlines the planned improvements and upcoming content for DevOps Basics. It reflects community requests and emerging industry trends.

> Want to influence the roadmap? [Open a topic request](https://github.com/tungbq/devops-basics/issues/new?template=new_topic_request.yml) or [vote on existing issues](https://github.com/tungbq/devops-basics/issues?q=is%3Aissue+is%3Aopen+label%3Aenhancement).

## Recently Added ✅

| Topic | Description |
|-------|-------------|
| Backstage | Developer portal framework by Spotify |
| SSH | Keys, tunnels, jump hosts and hardening |
| FluxCD | CNCF-graduated GitOps engine, complement to ArgoCD |
| Grafana | Metrics visualization and dashboards |
| Vault | HashiCorp Vault secrets management |
| OpenTofu | Open-source Terraform fork (Linux Foundation) |
| Trivy | Container and IaC security scanning |
| GCP | Google Cloud Platform |

## Upcoming Topics 🔜

These are planned or in-progress based on community demand and industry relevance:

| Topic | Category | Priority | Notes |
|-------|----------|----------|-------|
| **Crossplane** | IaC / Platform Eng | High | Kubernetes-native infrastructure management |
| **Dagger** | CI/CD | Medium | Portable CI/CD pipelines as code |
| **Pulumi** | IaC | Medium | IaC with real programming languages |
| **Cilium / eBPF** | Networking | Medium | eBPF-based networking and security for K8s |
| **Kustomize** | Kubernetes | Medium | Kubernetes-native config management |
| **OPA / Gatekeeper** | Security / Policy | Medium | Policy as code for Kubernetes |
| **Tekton** | CI/CD | Low | Kubernetes-native CI/CD pipelines |
| **Podman** | Containers | Low | Daemonless Docker alternative |
| **Vault (Advanced)** | Security | Medium | Advanced Vault patterns (PKI, dynamic secrets) |
| **GCP (Advanced)** | Cloud | Low | GKE, Cloud Run, Cloud Build deep dives |

## Planned Improvements 🛠️

### Content Quality

- [x] At least 5 exercises with solutions for most topics
- [x] Exercises run automatically every week, so they keep working
- [x] [Break-and-fix labs](./labs/README.md): something is broken, find out why and repair it
- [x] [Learning path](./getting-started/README.md): one app, from the first commit to monitoring
- [x] Lessons you can run for the eight most used topics
- [ ] The same kind of lesson for the other topics
- [ ] Comparison guides: Docker and Podman, Terraform and OpenTofu, Argo CD and Flux
- [ ] More runnable `advanced/` examples for topics that only have `basics/`

### Website ([devops.tungbq.dev](https://devops.tungbq.dev/))

- [x] Search, dark mode and a layout that works on phones
- [x] A title, description and share image of its own for every page
- [ ] Topic difficulty (Beginner / Intermediate / Advanced)

### Community & Discoverability

- [x] GitHub issue templates (bug report, topic request, content improvement)
- [ ] GitHub Discussions for Q&A
- [ ] Learning paths for different roles (SRE, Platform Engineer, Developer)
- [ ] Add repo to awesome-devops lists

### Automation

- [x] Broken link checker, twice a month
- [x] Script linting for all `.sh` files in CI
- [x] Check that every topic has a row in the README table

## Learning Paths (Planned) 🗺️

We plan to add structured learning paths for different DevOps roles:

- **DevOps Beginner**: Git → Shell → Docker → Kubernetes → CI/CD basics
- **Platform Engineer**: Kubernetes → Helm → Terraform → ArgoCD → Backstage → Crossplane
- **SRE/Ops**: Linux → Shell → Prometheus → Grafana → ELK → Kubernetes
- **Cloud Engineer**: AWS/Azure/GCP → Terraform → Kubernetes → CI/CD → Security

---

*Last updated: December 2026 — This roadmap is a living document and will be updated as we grow.*
