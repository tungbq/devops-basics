## 1. What is Terraform?

- https://developer.hashicorp.com/terraform/intro

### Overview

- HashiCorp Terraform is an infrastructure as code tool that lets you define both cloud and on-prem resources in human-readable configuration files that you can version, reuse, and share.
- You can then use a consistent workflow to provision and manage all of your infrastructure throughout its lifecycle. Terraform can manage low-level components like compute, storage, and networking resources, as well as high-level components like DNS entries and SaaS features.

### Terraform workflow

- https://developer.hashicorp.com/terraform/intro#how-does-terraform-work

### How it fits together

Terraform compares your code with its state and changes only the difference.

```mermaid
flowchart LR
  C[.tf files] --> I[init] --> P[plan] --> A[apply] --> R[Cloud resources]
  A --> S[(State)]
  S --> P
  I -. downloads .-> Pr[Providers] --> R
  M[Modules] -.- C
```

### Official website documentation of Terraform

- https://developer.hashicorp.com/terraform/docs

## 2. Prerequisites

- Basic linux command line skill and IaC concepts
- Cloud (if working with cloud provider)

## 3. Installation

### How to install Terraform?

- https://developer.hashicorp.com/terraform/tutorials/aws-get-started/install-cli

## 4. Basics of Terraform

### Terraform getting started

- https://developer.hashicorp.com/terraform/tutorials/aws-get-started

### Terraform Hello World

- See: [basics](./basics/)

## 5. Beyond the Basics

### Hands-On Example

- For more hands-on examples, visit [aws-lab-with-terraform projects](https://github.com/tungbq/aws-lab-with-terraform)

## 6. More...

### Looking for a Terraform sample project with best practice?

- Check out: [terraform-sample-project](https://github.com/tungbq/terraform-sample-project)

### Terraform cheatsheet

```bash
terraform init                      # download providers and modules
terraform fmt -check                # fail if files are not formatted
terraform validate                  # check the configuration
terraform plan -out=tfplan          # preview and save the changes
terraform apply tfplan              # apply exactly that plan
terraform output                    # show outputs
terraform state list                # list managed resources
terraform state show <address>      # show one resource
terraform workspace list            # list workspaces
terraform destroy                   # delete everything it manages
```

More commands: https://cmd.tungbq.dev/#terraform-commands

### Recommended Books

- _Terraform: Up and Running_ by Yevgeniy Brikman (O'Reilly).
