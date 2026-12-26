## 1. What is Groovy?

### Overview

- Groovy is a powerful, optionally typed and dynamic language, with static-typing and static compilation capabilities, for the Java platform aimed at improving developer productivity thanks to a concise, familiar and easy to learn .
- Groovy is being used for developing the Jenkins pipeline, so it better if we have the knowledge about this language

### Groovy workflow

- N/A

### How it fits together

A JVM scripting language, best known in DevOps through Jenkinsfiles.

```mermaid
flowchart LR
  S[Groovy script] --> C[Groovy compiler] --> B[JVM bytecode] --> J[Runs on the JVM]
  S --> P[Jenkinsfile and shared libraries]
  L[Java libraries] -.- J
```

### Official website documentation of Groovy

- https://groovy-lang.org/documentation.html

## 2. Prerequisites

- N/A

## 3. Installation

### How to install Groovy?

- See https://groovy-lang.org/install.html (I prefer using SDK man)
- Facing missing java issue while installing: Visit: [groovy-with-sdk-missing-java.md](.././../troubleshooting/installation/groovy-with-sdk-missing-java.md)

## 4. Basics of Groovy

### Groovy Hello World

- Check the [basic/](./basics/) directory to create a simple Groovy demo.

## 5. Beyond the Basics

### Hands-On Example

- TODO

## 6. More...

### Groovy extra resources

- TODO

### Recommended Books

- TODO
