## 1. What is Groovy?

### Overview

- Groovy is a powerful, optionally typed and dynamic language, with static-typing and static compilation capabilities, for the Java platform aimed at improving developer productivity thanks to a concise, familiar and easy to learn .
- Groovy is being used for developing the Jenkins pipeline, so it better if we have the knowledge about this language

### Groovy workflow

1. Write a `.groovy` script. It needs no class and no `main` method.
2. Run it with `groovy script.groovy`, or try single lines in `groovysh`.
3. Use Java classes and libraries directly when you need them.
4. In Jenkins, move repeated steps into a shared library and call them from the `Jenkinsfile`.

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

- A Java Development Kit (JDK)
- Basic programming knowledge. Java helps but is not required

## 3. Installation

### How to install Groovy?

- See https://groovy-lang.org/install.html (I prefer using SDK man)
- Facing missing java issue while installing: Visit: [groovy-with-sdk-missing-java.md](.././../troubleshooting/installation/groovy-with-sdk-missing-java.md)

## 4. Basics of Groovy

### Groovy Hello World

- Check the [basic/](./basics/) directory to create a simple Groovy demo.

## 5. Beyond the Basics

### Hands-On Example

- [collections-and-closures.groovy](./basics/collections-and-closures.groovy): closures, lists and maps
- [json-and-files.groovy](./basics/json-and-files.groovy): read and write JSON
- Next, use Groovy in a pipeline: [Jenkins advanced lab](../jenkins/advanced/)

## 6. More...

### Groovy extra resources

- [Official learning page](https://groovy-lang.org/learn.html)
- [Learn X in Y minutes: Groovy](https://learnxinyminutes.com/groovy/)
- [Jenkins shared libraries](https://www.jenkins.io/doc/book/pipeline/shared-libraries/)

### Recommended Books

- [Groovy in Action, Second Edition](https://www.manning.com/books/groovy-in-action-second-edition)
- [Programming Groovy 2](https://pragprog.com/titles/vslg2/programming-groovy-2/)
