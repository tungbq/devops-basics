## 1. What is Azure?

- https://azure.microsoft.com/en-us/resources/cloud-computing-dictionary/what-is-azure/

### Overview

The Azure cloud platform is more than 200 products and cloud services designed to help you bring new solutions to life—to solve today’s challenges and create the future. Build, run, and manage applications across multiple clouds, on-premises, and at the edge, with the tools and frameworks of your choice.


### How it fits together

How Azure organises resources, from tenant to workload.

```mermaid
flowchart TB
  T[Entra ID tenant] --> M[Management groups] --> S[Subscription] --> R[Resource group]
  R --> N[Virtual network]
  R --> C[VM, App Service or AKS]
  R --> D[(Storage and databases)]
  N --- C --> D
```

### Official website documentation of Azure

- https://learn.microsoft.com/en-us/azure/?product=popular

## 2. Prerequisites

- Familiarity with cloud concepts and basic Linux command-line usage would be beneficial for understanding Azure.

## 3. Installation

### How to install Azure?

- No need to install Azure, it's cloud environment

## 4. Basics of Azure

### 1. Getting started with Azure

- https://portal.azure.com/?quickstart=true#view/Microsoft_Azure_Resources/QuickstartCenterBlade

### 2. Azure Hello World

- Check the [**basic/**](./basics/) directory to create some Azure resources

## 5. Beyond the Basics

### Azure Architecture Center

- https://learn.microsoft.com/en-us/azure/architecture/

## 6. More

### Azure learning resource

- https://github.com/TheDevOpsHub/AzureHub

### Recommended Books

- _Learn Azure in a Month of Lunches_ by Iain Foulds (Manning).
- _Exam Ref AZ-104 Microsoft Azure Administrator_ by Harshul Patel and others (Microsoft Press).
