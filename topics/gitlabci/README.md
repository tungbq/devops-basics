## 1. What is Gitlab CI?

### Overview

GitLab CI/CD is a software development tool that allows organizations to implement “continuous” methodologies, including continuous integration (CI), continuous delivery (CD), and continuous deployment (also abbreviated to CD).

### Gitlab CI workflow

1. Add `.gitlab-ci.yml` at the root of the repository.
2. Define the stages and the jobs in each one.
3. A push or merge request creates a pipeline, and runners pick up its jobs.
4. Jobs in one stage run in parallel. By default the next stage starts when they all pass.
5. Artifacts pass files to later jobs, and `environment` keeps track of deployments.

### How it fits together

A pipeline is a series of stages executed by runners.

```mermaid
flowchart LR
  C[Commit or merge request] --> Y[.gitlab-ci.yml] --> B[build] --> T[test] --> D[deploy]
  R[GitLab Runner] -.- B
  B --> A[(Artifacts and registry)]
  D --> E[Environments]
```

### Official website documentation of Gitlab CI

- https://docs.gitlab.com/ (CI/CD page)

## 2. Prerequisites

- Basic linux command line skill, CICD, YAML

## 3. Installation

### How to install Gitlab CI?

#### Gitlab public

- Use https://gitlab.com/ (No need to install)

#### Gitlab self deployment

- https://docs.gitlab.com/ee/install/install_methods.html

## 4. Basics of Gitlab CI

### Getting started with Gitlab CI

- Visit https://docs.gitlab.com/ee/ci/quick_start/ for a comprehensive introduction.

### Gitlab CI Hello World

- Check the [basic/](https://github.com/tungbq/devops-basics/tree/main/topics/gitlabci/basics) directory to create a simple Gitlab CI demo.

## 5. Beyond the Basics

### Hands-On Example

- Explore a practical hands-on example in the [Gitlab CI examples](https://docs.gitlab.com/ee/ci/examples/) for more Gitlab CI concepts
- Check the [advanced/](./advanced//) for more Gitlab CI concepts

## 6. More...

### Gitlab CI YAML syntax reference

- https://docs.gitlab.com/ee/ci/yaml/

### Recommended Books

- _Automating DevOps with GitLab CI/CD Pipelines_ by Christopher Cowell, Nicholas Lotz and Chris Timberlake (Packt).
