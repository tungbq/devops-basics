## 1. What is Dynatrace?

### Overview

- Dynatrace is a revolutionary platform that delivers analytics and automation for unified observability and security.

- Source: https://docs.dynatrace.com/docs/get-started/what-is-dynatrace

### Official Website of Dynatrace

- https://www.dynatrace.com/

### Official Documentation of Dynatrace

- https://docs.dynatrace.com/docs

### What you can do with Dynatrace

<img src="https://dt-cdn.net/images/export-03-1700-728db4aec9.png" alt="drawing" height="400"/>

- See details at: https://docs.dynatrace.com/docs/shortlink/intro#get-started-with-the-platform

### How it fits together

One agent collects data; the platform links it and finds the root cause.

```mermaid
flowchart LR
  H[Hosts and containers] --> A[OneAgent] --> P[Dynatrace platform]
  P --> T[Topology map]
  P --> AI[Davis AI: root cause] --> N[Alerts]
  P --> D[Dashboards]
```

## 2. Prerequisites

- Basic knowledge of application and infrastructure monitoring.

## 3. Installation

### How to Install Dynatrace?

1. **Sign up for Dynatrace** if you don't already have an account, sign up for a free trial

   - https://www.dynatrace.com/trial

2. **Install OneAgent** by following the official steps to enable monitoring for hosts, applications, and containers:
   - [Dynatrace OneAgent Installation Guide](https://docs.dynatrace.com/docs/setup-and-configuration/dynatrace-oneagent/installation-and-operation)

## 4. Basics of Dynatrace

### Get started with Dynatrace

- https://docs.dynatrace.com/docs/get-started

### Dynatrace quick start guide

To start using Dynatrace, just create a free trial account, install OneAgent on a host, and see how Dynatrace immediately shows you the health and performance of that host.

- Follow this useful guide: https://docs.dynatrace.com/docs/get-started/get-started

### Dynatrace Hands-On

- See: [basics](./basics/)

## 5. More...

### Dynatrace Cheatsheet

Query an environment with the API. The token needs read access for what you ask.

```bash
export DT_URL=https://<environment-id>.live.dynatrace.com
export DT_TOKEN=<api-token>

curl -H "Authorization: Api-Token $DT_TOKEN" "$DT_URL/api/v2/problems"
curl -H "Authorization: Api-Token $DT_TOKEN" "$DT_URL/api/v2/metrics?pageSize=20"
curl -H "Authorization: Api-Token $DT_TOKEN" -G "$DT_URL/api/v2/entities" --data-urlencode 'entitySelector=type("HOST")'
```

On a monitored Linux host:

```bash
cd /opt/dynatrace/oneagent/agent/tools
sudo ./oneagentctl --version
sudo ./oneagentctl --get-server
sudo ./oneagentctl --set-host-group=web --restart-service
```

- OneAgent command line: https://docs.dynatrace.com/docs/ingest-from/dynatrace-oneagent/oneagent-configuration-via-command-line-interface

### Recommended Books

No current book stands out for this topic. The official docs are the best next read: https://university.dynatrace.com/
