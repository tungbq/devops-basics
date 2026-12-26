## 1. What is GitHub Action?

- https://docs.github.com/en/actions/learn-github-actions/understanding-github-actions

### Overview

GitHub Actions is a continuous integration and continuous delivery (CI/CD) platform that allows you to automate your build, test, and deployment pipeline. You can create workflows that build and test every pull request to your repository, or deploy merged pull requests to production.

### GitHub Action workflow

1. Add a workflow file under `.github/workflows/`.
2. Choose the events that start it, such as `push` or `pull_request`.
3. Each job gets a runner and runs its steps: reusable actions or shell commands.
4. Jobs run in parallel unless `needs` puts them in order.
5. Read the result on the pull request. A deploy job can wait for an environment approval.

### How it fits together

An event starts a workflow; jobs run on runners.

```mermaid
flowchart LR
  E[Event: push, PR, schedule] --> W[Workflow YAML]
  W --> J1[Job: test] --> J2[Job: build] --> J3[Job: deploy]
  J1 -. runs on .-> R[Runner]
  J2 --> A[(Artifacts and cache)]
```

### Official website documentation of GitHub Action

- https://docs.github.com/en/enterprise-cloud@latest/actions

## 2. Prerequisites

- Basic linux command line skill, CICD, YAML

## 3. Installation

### How to install GitHub Action?

- No need to install, it's built along with GitHub server

## 4. Basics of GitHub Action

### Getting started with GitHub Action

- Visit https://docs.github.com/en/enterprise-cloud@latest/actions/quickstart for a comprehensive introduction.

### GitHub Action Hello World

- Check the [basic/](./basics/) directory to create a simple GitHub Action demo.

## 5. Beyond the Basics

### Hands-On Example

- Explore a practical hands-on example in the [learn-github-actions](https://docs.github.com/en/enterprise-cloud@latest/actions/learn-github-actions) for more GitHub Action concepts

## 6. More...

### Awesome GitHub workflow

- Visit [awesome-workflow](https://github.com/tungbq/awesome-workflow)

### Recommended Books

- _Learning GitHub Actions_ by Brent Laster (O'Reilly).
