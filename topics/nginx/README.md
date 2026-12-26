## 1. What is Nginx?

### Overview

- Nginx is an open source web server, also widely used as a reverse proxy, load balancer and content cache.

### Nginx workflow

1. Write `server` and `location` blocks in `nginx.conf` or `conf.d/*.conf`.
2. Check the configuration with `nginx -t`.
3. Apply it with `nginx -s reload`. Requests already running finish on the old workers.
4. Watch the access and error logs.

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

```bash
docker run -d --name my-nginx -p 8081:80 nginx:alpine
curl http://localhost:8081
docker rm -f my-nginx   # clean up
```

- Image options: https://hub.docker.com/_/nginx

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

```bash
nginx -v           # version
nginx -t           # test the configuration
nginx -T           # print the whole configuration in use
nginx -s reload    # apply changes without dropping connections

# With the container from the section above
docker exec my-nginx nginx -t
docker logs -f my-nginx
```

### Recommended Books

- _NGINX Cookbook_ by Derek DeJonghe (O'Reilly).
