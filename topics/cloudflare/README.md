## 1. What is Cloudflare?

### Overview

- Cloudflare is one of the biggest networks operating on the Internet. People use Cloudflare services for the purposes of increasing the security and performance of their web sites and services.

### How it fits together

Traffic passes through Cloudflare before it reaches your server.

```mermaid
flowchart LR
  U[User] --> D[DNS] --> E[Edge: CDN and TLS] --> W[WAF and DDoS protection] --> O[Origin server]
  E --> K[Workers: code at the edge]
  T[Tunnel] -. private link .- O
```

### Official website of Cloudflare

- https://www.cloudflare.com/

### Official documentation website of Cloudflare

- https://developers.cloudflare.com/

## 2. Prerequisites

- Basic networking, DNS, webserver knowledge are helpful.

## 3. Installation

### How to use Cloudflare?

- Start using Cloudflare service at: https://dash.cloudflare.com/

## 4. Basics of Cloudflare

### Cloudflare getting started

- Begginner's Guide: https://developers.cloudflare.com/learning-paths/get-started/

### Cloudflare Hands on

- See: [basics](./basics/)

## 5. More...

### Cloudflare cheatsheet

Check what Cloudflare is doing for a site:

```bash
dig +short example.com                            # proxied records return Cloudflare addresses
curl -sI https://example.com | grep -i cf-ray     # present when traffic goes through Cloudflare
curl -s https://example.com/cdn-cgi/trace         # data centre, HTTP and TLS version
```

Deploy Workers and Pages with Wrangler:

```bash
npx wrangler login                  # sign in
npx wrangler whoami                 # show the account
npx wrangler init my-worker         # new project
npx wrangler dev                    # run locally
npx wrangler deploy                 # publish the Worker
npx wrangler tail                   # stream live logs
npx wrangler secret put API_KEY     # store a secret
npx wrangler rollback               # go back to the previous version
npx wrangler pages deploy ./dist    # publish a static site to Pages
```

### Reference Architecture

- https://developers.cloudflare.com/reference-architecture/

### Recommended Books

No current book stands out for this topic. The official docs are the best next read: https://developers.cloudflare.com/learning-paths/
