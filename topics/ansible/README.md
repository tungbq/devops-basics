## 1. What is Ansible

### Overview

- Ansible configures servers and deploys applications from YAML files called playbooks. It works over SSH, so the servers need no agent.
- See: https://opensource.com/resources/what-ansible

### Ansible Diagram

![ansible-diagram](https://www.interviewbit.com/blog/wp-content/uploads/2022/06/Why-use-Ansible-768x449.png)

(Image source provided by https://www.interviewbit.com/blog/ansible-architecture/)

### How it fits together

A control node pushes configuration over SSH; managed hosts need no agent.

```mermaid
flowchart LR
  P[Playbook] --> C[Control node]
  I[Inventory] --> C
  C -- SSH --> H1[Web host]
  C -- SSH --> H2[DB host]
  P -. uses .-> M[Roles and modules]
```

### Official website documentation of Ansible

- Visit https://www.ansible.com/

## 2. Installation

### How to install Ansible?

- Follow this guide: https://docs.ansible.com/ansible/latest/installation_guide/intro_installation.html#installing-ansible

## 3. Basics of Ansible

### Getting started with Ansible

- https://docs.ansible.com/ansible/latest/network/getting_started/basic_concepts.html#basic-concepts

### Ansible Helloworld ⭐

- Visit [ansible/basics/helloworld](./basics/helloworld/)

## 4. Beyond the Basics

### Exploring Advanced Examples

- Checkout [advanced](https://github.com/tungbq/devops-basics/tree/main/topics/ansible/advanced)

## 5. More

### Ansible playbook cheatsheet

- https://docs.ansible.com/ansible/latest/cli/ansible-playbook.html#ansible-playbook

### Recommended Books

- _Ansible for DevOps_ by Jeff Geerling (Leanpub).
- _Ansible: Up and Running_ by Bas Meijer, Lorin Hochstein and Rene Moser (O'Reilly).
