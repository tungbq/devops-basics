## 1. What is Jenkins?

### Overview

- The leading open source automation server, Jenkins provides hundreds of plugins to support building, deploying and automating any project.

### Jenkins workflow

- N/A

### How it fits together

The controller schedules pipelines onto agents.

```mermaid
flowchart LR
  G[(Git)] -- webhook --> C[Jenkins controller]
  J[Jenkinsfile] --> C
  C --> A1[Agent: build] --> A2[Agent: test] --> D[Deploy]
  P[Plugins and credentials] -.- C
```

### Official website documentation of Jenkins

- https://www.jenkins.io/doc/

## 2. Prerequisites

- K8s, docker, linux

## 3. Installation

### How to install Jenkins?

- https://www.jenkins.io/doc/book/installing/

### Install Jenkins with Docker

- See [deploy-jenkins/README.md](../helm/advanced/hands-on/deploy-jenkins/README.md)

## 4. Basics of Jenkins

### Jenkins getting started

- https://www.jenkins.io/doc/book/pipeline/getting-started/

### Jenkins Hello World

- See: [Jenkins Hello world](./basics/README.md)

## 5. Beyond the Basics

### Hands-On Example

- Check the [advanced/](./advanced/) directory for more Jenkins examples.

## 6. More...

### Jenkins cheatsheet

- N/A

### Recommended Books

- N/A
