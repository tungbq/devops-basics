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

- N/A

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

- N/A

### Recommended Books

- N/A
