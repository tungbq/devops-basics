## 1. What is Openstack?

### Overview

OpenStack is a cloud operating system that controls large pools of compute, storage, and networking resources throughout a datacenter, all managed through a dashboard that gives administrators control while empowering their users to provision resources through a web interface.

### Openstack Architecture

For a deeper understanding, refer to the [Openstack Architecture documentation](https://www.openstack.org/openstack-map).

### How it fits together

Separate services that together form a private cloud.

```mermaid
flowchart TB
  U[User or Horizon dashboard] --> K[Keystone: identity]
  K --> N[Nova: compute]
  N --> G[Glance: images]
  N --> Ne[Neutron: network]
  N --> C[Cinder: block storage]
  S[Swift: object storage] -.- K
```

### Official website documentation of Openstack

- Access the complete [Official Openstack documentation](https://docs.openstack.org/2023.2/) for detailed information and references.

## 2. Prerequisites

- OS/Linux and Cloud concepts

## 3. Installation

### How to install Openstack?

- Follow the steps outlined in the [Openstack installation documentation](https://docs.openstack.org/2023.2/install/) for both local development and production environments.
- Or use the installation script in [basics](./basics/)

## 4. Basics of Openstack

### Getting started with Openstack

- Refer to the [official Openstack getting started documentation](https://docs.openstack.org/install-guide/get-started-with-openstack.html) for a comprehensive introduction.

### Openstack Hello World

- Run the [basic/openstack-helm.sh](./basics/openstack-helm.sh) script to execute a simple Openstack "Hello World" demonstration.

## 5. Beyond the Basics

### Hands-On Example

Try one of these on a spare virtual machine (not your main computer):

- [DevStack](https://docs.openstack.org/devstack/latest/): a full OpenStack from source, for learning and development
- [MicroStack](https://canonical.com/microstack): a packaged OpenStack that installs in a few commands

Then work through the basic tasks: create a project and a user, upload an image, create a network, launch an instance and attach a volume.

## 6. More

### Openstack Cheatsheet

- Use the [Openstack cheatsheet](https://ubuntu.com/openstack/openstack-cheat-sheet) as a quick reference guide for Openstack commands and functionalities.

### Recommended Books

- [OpenStack Cloud Computing Cookbook - Fourth Edition](https://a.co/d/34FukGa)
