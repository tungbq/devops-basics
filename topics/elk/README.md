## 1. What is ELK?

- https://www.elastic.co/what-is/elk-stack

### Overview

- Elasticsearch is the heart of the free and open Elastic Stack
- Discover, iterate, and resolve with ES|QL on Kibana

### ELK Architecture

![elk_architecture](../../assets/images/elk/elk_architecture.png)

### How it fits together

Logs are shipped, parsed, indexed and then searched.

```mermaid
flowchart LR
  S[Apps and servers] --> B[Beats: ship] --> L[Logstash: parse] --> E[(Elasticsearch: index)] --> K[Kibana: search and visualise]
  B -. simple logs .-> E
```

### Official website documentation of ELK

- https://www.elastic.co/guide/index.html

## 2. Prerequisites

- Basic Linux, Docker and YAML
- A machine with at least 4 GB of free memory for the local lab
- Some idea of what your application logs look like, especially JSON

## 3. Installation

### How to install ELK?

- Installing the Elastic Stack: https://www.elastic.co/guide/en/elastic-stack/current/installing-elastic-stack.html

## 4. Basics of ELK

### Getting started with ELK

- Refer to the [Official ELK getting started documentation](https://www.elastic.co/guide/en/elasticsearch/reference/current/getting-started.html) for a comprehensive introduction.

### ELK Hello World

- Check the [helloworld/](./basics/helloworld/) directory to create a simple ELK demo.

## 5. Beyond the Basics

### Hands-On Example

- Ingest pipelines, data streams and lifecycle policies: [advanced/](./advanced/)
- Reference: [Elasticsearch guide](https://www.elastic.co/guide/en/elasticsearch/reference/current/index.html)

## 6. More

### ELK learning resource

- Elastic training: https://www.elastic.co/training
- Elastic documentation: https://www.elastic.co/guide/index.html

### Recommended Books

- _Elasticsearch in Action_ by Madhusudhan Konda (Manning).
