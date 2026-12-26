## 1. What is Azure DevOps?

### Overview

Azure DevOps supports a collaborative culture and set of processes that bring together developers, project managers, and contributors to develop software.
It allows organizations to create and improve products at a faster pace than they can with traditional software development approaches.

### Azure DevOps workflow

1. Plan the work as items in Boards and pick one up.
2. Branch in Repos, commit, and open a pull request linked to the work item.
3. Branch policies require a passing build and a reviewer before the merge.
4. Pipelines build and test the code, then publish one artifact.
5. Deploy stages promote that same artifact to test and then production, with an approval before production.

### How it fits together

One product covering the path from work item to deployment.

```mermaid
flowchart LR
  B[Boards] --> R[Repos] --> P[Pipelines: build and test] --> A[Artifacts] --> D[Deploy stages]
  T[Test Plans] -.- P
```

### Official website documentation of Azure DevOps

- https://learn.microsoft.com/en-us/azure/devops

## 2. Prerequisites

- Understanding the basic CICD concept would be helpful

## 3. Installation

### How to install Azure DevOps?

- No need to install, just use: https://dev.azure.com/

## 4. Basics of Azure DevOps

### Azure DevOps quick start

- See [Create first pipeline](https://learn.microsoft.com/en-us/azure/devops/pipelines/create-first-pipeline)

### Azure DevOps Hello World

- Check the [basic/](https://github.com/tungbq/devops-basics/tree/main/topics/azuredevops/basics) directory to create a simple Azure DevOps pipeline.

## 5. Beyond the Basics

### Hands-On Example

- Check the [advanced/](./advanced/) directory for more Azure DevOps examples.

## 6. More...

### Recommended Books

- *Azure DevOps Explained* (Zaal, Demiliani, Malik), Packt
- *Implementing Azure DevOps Solutions* (Been, van der Gaag), Packt

### Certification

- [DevOps Engineer Expert (AZ-400)](https://learn.microsoft.com/en-us/credentials/certifications/devops-engineer/)
