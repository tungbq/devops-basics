## 1. What is AWS?

- https://aws.amazon.com/what-is-aws/

### Overview

Amazon Web Services (AWS) is the world’s most comprehensive and broadly adopted cloud, offering over 200 fully featured services from data centers globally. Millions of customers—including the fastest-growing startups, largest enterprises, and leading government agencies—are using AWS to lower costs, become more agile, and innovate faster.

### AWS Architecture

- AWS Architecture Center, with reference diagrams: https://aws.amazon.com/architecture/
- Well-Architected Framework: https://docs.aws.amazon.com/wellarchitected/latest/framework/welcome.html

### How it fits together

A typical web application on AWS.

```mermaid
flowchart LR
  U[Users] --> R[Route 53] --> CF[CloudFront] --> ALB[Load balancer]
  subgraph VPC
    ALB --> C[EC2, ECS or EKS] --> DB[(RDS)]
  end
  C --> S3[(S3)]
  IAM[IAM] -.- C
  CW[CloudWatch] -.- C
```

### Official website documentation of AWS

- https://docs.aws.amazon.com/

## 2. Prerequisites

- Familiarity with cloud concepts and basic Linux command-line usage would be beneficial for understanding AWS.

## 3. Installation

### How to install AWS?

- No need to install AWS, it's cloud environment

## 4. Basics of AWS

### 1. Getting started with AWS

- Refer to the [official AWS getting started documentation](https://aws.amazon.com/getting-started/) for a comprehensive introduction.

### 2. AWS Hello World

- Check the [basic/](./basics/) directory to create a simple AWS EC2.

## 5. Beyond the Basics

### Hands-On Example

- Explore a practical hands-on example in the [AWS hands-on](https://aws.amazon.com/getting-started/hands-on) to quickly start using AWS.

## 6. More

### AWS learning resource

- https://github.com/tungbq/AWS-LearningResource

### Recommended Books

- _Amazon Web Services in Action_ by Andreas and Michael Wittig (Manning).
- _AWS Certified Solutions Architect Study Guide_ by Ben Piper and David Clinton (Sybex).
