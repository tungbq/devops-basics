## 1. What is Nginx?

### Overview

- The leading open source automation server, Nginx provides hundreds of plugins to support building, deploying and automating any project.

### Nginx workflow

- N/A

### How it fits together

One server block can serve files, proxy, balance and limit requests.

```mermaid
flowchart LR
  U[Client] --> S[server block] --> L{location}
  L --> F[Static files]
  L --> P[proxy_pass] --> Up[upstream] --> A1[app 1]
  Up --> A2[app 2]
```

### Official website documentation of Nginx

- https://nginx.org/

## 2. Prerequisites

- Basic networking, HTTP, Linux

## 3. Installation

### How to install Nginx?

- https://nginx.org/en/docs/install.html

### Install Nginx with Docker

- TODO

## 4. Basics of Nginx

### Nginx getting started

- Begginner's Guide: https://nginx.org/en/docs/beginners_guide.html

### Nginx Hello World

- See: [basics](./basics/)

## 5. Beyond the Basics

### Hands-On Example

- Check the [advanced/](./advanced/) directory for more Nginx examples.

## 6. More...

### Admin guide

- https://docs.nginx.com/nginx/admin-guide/

### Nginx cheatsheet

- N/A

### Recommended Books

- N/A
