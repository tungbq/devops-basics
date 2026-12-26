## 1. What is Grafana?

- https://grafana.com/

### Overview

- Grafana is an open-source platform for monitoring and observability that visualizes metrics, logs, and traces from various data sources.

### How it fits together

Grafana queries data where it lives; it does not store your metrics.

```mermaid
flowchart LR
  P[(Prometheus)] --> G[Grafana]
  L[(Loki)] --> G
  S[(SQL and cloud sources)] --> G
  G --> D[Dashboards]
  G --> A[Alert rules] --> N[Email, chat, on-call]
```

### Official website documentation of Grafana

- https://grafana.com/docs/

## 2. Prerequisites

- Basic Linux and Docker
- A data source to query. Prometheus is the usual first one, see [Prometheus](../prometheus/)

## 3. Installation

### How to install Grafana?

- Installing Grafana: https://grafana.com/docs/grafana/latest/installation/

## 4. Basics of Grafana

### Getting started with Grafana

- Refer to the [Official Grafana getting started documentation](https://grafana.com/docs/grafana/latest/getting-started/) for a comprehensive introduction.

### Grafana Hello World

- Check the [helloworld/](./basics/helloworld/) directory to create a simple Grafana demo (with Prometheus as data source).

## 5. Beyond the Basics

### Hands-On Example

- Explore a practical hands-on example in the [Grafana hands-on](https://grafana.com/tutorials/) for more Grafana concepts

## 6. More

### Grafana learning resource

- Official tutorials: https://grafana.com/tutorials/
- Try dashboards in the browser: https://play.grafana.org/

### Recommended Books

- _Observability with Grafana_ by Rob Chapman and Peter Holmes (Packt).