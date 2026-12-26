## 1. What is Jenkins?

### Overview

- The leading open source automation server, Jenkins provides hundreds of plugins to support building, deploying and automating any project.

### Jenkins workflow

1. Commit a `Jenkinsfile` next to the code.
2. A webhook or a scheduled poll tells Jenkins that something changed.
3. The controller sends each stage to an agent.
4. Stages build, test and deploy, waiting for approval where you ask for it.
5. Logs, test results and artifacts stay on the build page, and failures send a notification.

### How it fits together

The controller schedules pipelines onto agents.

```mermaid
flowchart LR
  G[(Git)] -- webhook --> C[Jenkins controller]
  J[Jenkinsfile] --> C
  C --> A1[Agent: build] --> A2[Agent: test] --> D[Deploy]
  P[Plugins and credentials] -.- C
```

### Official website documentation of Jenkins

- https://www.jenkins.io/doc/

## 2. Prerequisites

- K8s, docker, linux

## 3. Installation

### How to install Jenkins?

- https://www.jenkins.io/doc/book/installing/

### Install Jenkins with Docker

- See [deploy-jenkins/README.md](../helm/advanced/hands-on/deploy-jenkins/README.md)

## 4. Basics of Jenkins

### Jenkins getting started

- https://www.jenkins.io/doc/book/pipeline/getting-started/

### Jenkins Hello World

- See: [Jenkins Hello world](./basics/README.md)

## 5. Beyond the Basics

### Hands-On Example

- Check the [advanced/](./advanced/) directory for more Jenkins examples.

## 6. More...

### Jenkins cheatsheet

Jenkins has a command line client. Set the Jenkins URL in the system settings first, and use an API token.

```bash
curl -sO http://localhost:8080/jnlpJars/jenkins-cli.jar
alias jk='java -jar jenkins-cli.jar -s http://localhost:8080/ -webSocket -auth <user>:<api-token>'

jk who-am-i                         # check the login
jk list-jobs                        # list jobs
jk build my-job -s -v               # build, wait and show the log
jk console my-job                   # log of the last build
jk get-job my-job > job.xml         # export a job
jk create-job copy < job.xml        # create a job from that file
jk list-plugins                     # installed plugins
jk safe-restart                     # restart after running builds finish
```

- Build pipeline steps in the browser: `<your-jenkins-url>/pipeline-syntax/`
- CLI reference: https://www.jenkins.io/doc/book/managing/cli/

### Recommended Books

- _Jenkins 2: Up and Running_ by Brent Laster (O'Reilly).
