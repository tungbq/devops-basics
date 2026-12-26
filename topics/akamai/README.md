## Akamai

### 1. What is Akamai?

**Overview**
Akamai is one of the world’s largest content delivery networks (CDNs), providing secure and high-performance services to accelerate and protect applications, APIs, and websites.
It acts as an edge platform to deliver content closer to users, reduce latency, and mitigate traffic spikes and DDoS attacks.

> See: [https://www.akamai.com/products](https://www.akamai.com/products)

**Akamai Diagram**
See [How it fits together](#how-it-fits-together) at the end of this page.

**Official Website of Akamai**
[https://www.akamai.com/](https://www.akamai.com/)

**Official Documentation**
[https://techdocs.akamai.com/](https://techdocs.akamai.com/)

### 2. Prerequisites

To start working with Akamai services:

- A registered Akamai account (with access to Control Center)
- Basic knowledge of HTTP, DNS, and CDN concepts
- (Optional) Familiarity with your web server or cloud platform
- For automation: Akamai API client or CLI installed

### 3. Akamai Basics

**Getting Started with Akamai**
Start here: [https://techdocs.akamai.com/home](https://techdocs.akamai.com/home)

**Key Concepts:**

- **Edge Servers**: Akamai's distributed servers that cache content closer to users
- **Property**: A configuration to control how your site behaves on the Akamai edge
  - Property Manager: https://techdocs.akamai.com/property-mgr/docs/welcome-prop-manager
- **EdgeWorkers**: Akamai’s serverless compute at the edge
- **Content Purging**: Clearing stale content from edge cache

### 4. Common Use Cases & Hands-On

**Simple CDN Configuration**
Use Akamai Control Center to create a property and set up edge delivery for your static site or web app.

**Use Case: Route by Path**
Route requests like `/app1`, `/app2` to different origins (e.g., Azure Front Door, HTTPD server).

**EdgeWorkers Hello World ⭐**
Run a basic JavaScript function at the edge with EdgeWorkers.
See: [basics](./basics/)

### 5. Advanced Topics

**Integrate with Azure / Multi-CDN Setup**

- Use Akamai in front of Azure Front Door
- Geo-routing and failover between multiple origins

**Checklist for Azure behind Akamai**

1. Set the property's [origin server](https://techdocs.akamai.com/property-mgr/docs/origin-server) to your Azure hostname (for example `myapp.azurewebsites.net`).
2. Send a `Host` header the Azure service accepts: its own hostname, or your custom domain once it is added in Azure.
3. Use HTTPS from the edge to the origin and verify the origin certificate.
4. Cache static files at the edge; do not cache responses that depend on the signed-in user.
5. Restrict the origin so it only accepts traffic from Akamai (IP allow list such as Site Shield, or a secret header that the origin checks).

**Security Features**

- Web Application Firewall (WAF)
- Bot Manager
- DDoS Protection (Kona Site Defender)

### 6. More...

**Akamai Developer Resources**

- https://community.akamai.com/customers/s/?language=en_US

**Trying it out**
The CDN and EdgeWorkers need an Akamai contract. Without one, use the [practice page](./practice/), which models the edge with Nginx.

**Recommended Books**
No current book stands out for this topic. The official docs are the best next read: https://techdocs.akamai.com/

### How it fits together

A CDN answers from a server near the user and only goes to your origin when it must.

```mermaid
flowchart LR
  U[User] --> E[Akamai edge server]
  E -- cache hit --> U
  E -- cache miss --> W[WAF and rules] --> O[Your origin]
```
