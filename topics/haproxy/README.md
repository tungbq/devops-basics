## 1. What is HAProxy?

### Overview

HAProxy is a free and open source software that provides a high availability load balancer and Proxy for TCP and HTTP-based applications that spreads requests across multiple servers. It is written in C and has a reputation for being fast and efficient.

### How it fits together

Frontends accept traffic, rules pick a backend, health checks remove bad servers.

```mermaid
flowchart LR
  U[Clients] --> F[frontend: bind port] --> A{ACL rules}
  A --> B1[backend api] --> S1[server 1]
  B1 --> S2[server 2]
  A --> B2[backend static] --> S3[server 3]
  H[Health checks] -.- B1
```

### Official website documentation of HAProxy

- https://HAProxy.org/

## 2. Prerequisites

- Basic networking, HTTP, Linux

## 3. Installation

### How to install HAProxy?

- https://github.com/haproxy/haproxy/tree/master?tab=readme-ov-file#installation

### Install HAProxy with Docker

- https://hub.docker.com/_/haproxy

## 4. Basics of HAProxy

### HAProxy lab

- See: [basics](./basics/)

## 5. Beyond the Basics

### Hands-On Example

- Check the [advanced/](./advanced/) directory for more HAProxy examples.

## 6. More...

### Admin guide

- https://docs.haproxy.org/dev/management.html

### HAProxy cheatsheet

- https://docs.haproxy.org/dev/configuration.html

### Recommended Books

- _Load Balancing with HAProxy_ by Nick Ramirez (2016).
- Current reference: https://docs.haproxy.org/
