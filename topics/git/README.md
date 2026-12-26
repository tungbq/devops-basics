## 1. What is Git?

- https://git-scm.com/book/en/v2/Getting-Started-What-is-Git%3F

### Overview

Git is a free and open source distributed version control system designed to handle everything from small to very large projects with speed and efficiency.

### Git workflow

- ![Git workflow](https://github.com/kubernetes/community/blob/master/contributors/guide/git_workflow.png)

### How it fits together

Changes move from your files to a shared repository in clear steps.

```mermaid
flowchart LR
  W[Working tree] -- git add --> S[Staging area] -- git commit --> L[Local repo] -- git push --> R[(Remote repo)]
  R -- git fetch --> L
  L -- git switch or merge --> W
```

### Official website documentation of Git

- https://git-scm.com/
- https://github.com/git-guides

## 2. Prerequisites

- Basic linux command line skill

## 3. Installation

### How to install Git?

- https://github.com/git-guides/install-git

## 4. Basics of Git

### Getting started with Git

- Visit https://git-scm.com/video/get-going for a comprehensive introduction.

### Git Hello World

- Check the [helloworld/](https://github.com/tungbq/devops-basics/tree/main/topics/git/basics/hello-world) directory to create a simple Git demo.

## 5. Beyond the Basics

### Hands-On Example

- Explore a practical hands-on example in the [Git hands-on](https://www.elastic.co/guide/en/elasticsearch/reference/current/index.html) for more Git concepts

## 6. More

### Git guides page

- https://github.com/git-guides

### Git cheatsheet

- https://git-scm.com/cheat-sheet
- https://education.github.com/git-cheat-sheet-education.pdf

### Recommended Books

- _Pro Git_ by Scott Chacon and Ben Straub (Apress). Free to read: https://git-scm.com/book
