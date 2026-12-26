## 1. What is Packer?

### Overview

- Packer is a tool that lets you create identical machine images for multiple platforms from a single source template.
- Packer can create golden images to use in image pipelines.

### How it fits together

Bake a machine image once, then launch identical servers from it.

```mermaid
flowchart LR
  T[HCL template] --> B[Builder: temporary VM] --> P[Provisioners: shell, Ansible] --> I[(Machine image)]
  I --> S1[Server]
  I --> S2[Server]
```

### Official website documentation of Packer

- https://www.packer.io/

## 2. Prerequisites

- Basic Linux and command line
- Somewhere to build images: a cloud account, or Docker or VirtualBox on your machine
- Knowing [Terraform](../terraform/) helps, because both use HCL

## 3. Installation

### How to install Packer?

- https://developer.hashicorp.com/packer/install

## 4. Basics of Packer

### Packer getting started

- Begginner's Guide: https://developer.hashicorp.com/packer/tutorials

### Packer Hands on

- See: [basics](./basics/)

## 5. More...

### Packer cheatsheet

```bash
packer init .                       # install the plugins the template needs
packer fmt .                        # format the HCL files
packer validate .                   # check the template
packer inspect .                    # list variables and builds
packer build .                      # build the images
packer build -var name=web .        # set a variable
packer build -only=null.demo .      # build one source only (type.name)
packer plugins installed            # list installed plugins
```

### Recommended Books

No current book stands out for this topic. The official docs are the best next read: https://developer.hashicorp.com/packer/docs
