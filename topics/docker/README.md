## 1. What is Docker?

### Overview

Docker is a platform designed to make it easier to create, deploy, and run applications using containers. It allows for packaging applications and their dependencies into containers.

### Docker Architecture

For a deeper understanding, refer to the [Docker Architecture documentation](https://docs.docker.com/get-started/overview/#docker-architecture).

### How it fits together

An image is built from a Dockerfile, stored in a registry, and run as containers.

```mermaid
flowchart LR
  F[Dockerfile] -- build --> I[Image]
  I -- push --> R[(Registry)]
  R -- pull --> I
  I -- run --> C[Container]
  C --- V[(Volume)]
  C --- N[Network]
```

### Official website documentation of docker

- Access the complete [official Docker documentation](https://docs.docker.com) for detailed information and references.

## 2. Prerequisites

- Familiarity with containerization concepts and basic Linux command-line usage would be beneficial for understanding Docker.

## 3. Installation

### How to install Docker?

- Follow the steps outlined in the [Docker installation documentation](https://docs.docker.com/engine/install/) for both local development and production environments.

## 4. Basics of Docker

### Getting started with Docker

- Refer to the [official Docker getting started documentation](https://docs.docker.com/get-started/) for a comprehensive introduction.

### Docker Hello World

- Run the [basic/docker-helloworld.sh](./basics/docker-helloworld.sh) script to execute a simple Docker "Hello World" demonstration.

### Top Docker commands

- Checkout [basic/top-docker-cmd.md](./basics/top-docker-cmd.md)

## 5. Beyond the Basics

### Hands-On Example

- Explore a practical hands-on example in the [advanced directory](https://github.com/tungbq/devops-basics/tree/main/topics/docker/advanced) to quickly start using Docker.

## 6. More

### Docker Cheatsheet

- Use the [Docker CLI reference](https://docs.docker.com/reference/cli/docker/) as a quick reference guide for Docker commands and functionalities.

### Recommended Books

- _Docker in Action, Second Edition_ by Jeff Nickoloff (Author), Stephen Kuenzli (Author). Link [Docker in Action](https://www.amazon.com/Docker-Action-Jeff-Nickoloff/dp/1617294764)
