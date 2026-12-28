<h1 align="center"><img src="https://upload.wikimedia.org/wikipedia/commons/0/05/Devops-toolchain.svg" width="500"></h1>
<h1 align="center">DevOps Basics</h1>

<p align="center">🚀 Practical and document place for DevOps toolchain 💝</p>
<p align="center">With comprehensive documentation, basic hands-on scripts, advanced examples, and additional resources for a variety of DevOps tools</p>

<p align="center">
  <!-- ALL-CONTRIBUTORS-BADGE:START - Do not remove or modify this section -->
  <a href="#contributors-" target="_blank"><img alt="👪 All Contributors: 34" src="https://img.shields.io/badge/all_contributors-34-blue.svg?style=flat-square" /></a>
  <!-- ALL-CONTRIBUTORS-BADGE:END -->
  <a href="https://img.shields.io/github/last-commit/tungbq/devops-basics/main"><img alt="last commit" src="https://img.shields.io/github/last-commit/tungbq/devops-basics/main" /></a>
  <a href="https://github.com/tungbq/devops-basics/releases"><img alt="devops-basic release" src="https://img.shields.io/github/release/tungbq/devops-basics.svg" /></a>
  <a href="https://github.com/tungbq/devops-basics/stargazers"><img alt="GitHub Repo stars" src="https://img.shields.io/github/stars/tungbq/devops-basics"/></a>
</p>

## Introduction :wave:

You are new to DevOps or want to learn some DevOps tools, or you are already a DevOps engineer, and you are looking for DevOps documents and a place to practice DevOps tools? This repository will assist you in enhancing your DevOps skills and serve as a bookmark for documents related to DevOps. Key features include:

- **Wide range of topics**: Explore **40+** important DevOps subjects like Docker, Kubernetes, Terraform, Ansible, Cloud services, System Architecture, Monitoring, Security, and more.
- **Useful resources**: Each topic comes with an overview, official documentation links, cheatsheets, and extra resources to help you learn more.
- **Hands-On practice**: Get basic examples for each topic so you can try out what you learn.
- **Break-and-fix labs**: Repair systems that fail in the way real ones do, and let a check tell you whether you did. See the [labs](./labs/).
- **Advanced examples**: Once you've grasped the basic concepts, exploring advanced examples will further elevate your skills.
- **Security-first**: DevSecOps topics including Vault, Trivy, Snyk, and SonarQube for secure-by-default pipelines.

This is the **first** repo of my DevOps trio repositories: [**devops-basics**](https://github.com/tungbq/devops-basics) ↔️ [devops-practice](https://github.com/tungbq/devops-practice) ↔️ [devops-project](https://github.com/tungbq/devops-project), designed to help you learn, practice, and apply DevOps.


## Getting started :rocket:

### What is DevOps?

DevOps combines development (Dev) and operations (Ops) to increase the efficiency, speed, and security of software development and delivery compared to traditional processes. A more nimble software development lifecycle results in a competitive advantage for businesses and their customers (source: GitLab)

For a deeper understanding, please refer to the definition from the big company:

- From AWS: [What is DevOps?](https://aws.amazon.com/devops/what-is-devops/)
- From GitLab: [What is DevOps?](https://about.gitlab.com/topics/devops/)
- From Microsoft: [What is DevOps?](https://learn.microsoft.com/en-us/devops/what-is-devops)
- From Atlassian: [What is DevOps?](https://www.atlassian.com/devops)

### Roadmap

- ➡️ [roadmap.sh/devops](https://roadmap.sh/devops)
- ➡️ [DevOps toolchain](https://en.wikipedia.org/wiki/DevOps_toolchain)

## The DevOps map :world_map:

Every topic in this repo has a place here. What you observe in production feeds the next round of planning.

```mermaid
%%{init: {"themeVariables": {"fontSize": "24px"}}}%%
flowchart TB
  subgraph PLAN["1. Plan and code"]
    direction LR
    PLAN0["Agile"] ~~~ PLAN1["Architecture"] ~~~ PLAN2["Coding"] ~~~ PLAN3["Git"] ~~~ PLAN4["Python"] ~~~ PLAN5["Shell"] ~~~ PLAN6["Groovy"] ~~~ PLAN7["SQL"]
  end
  subgraph CI["2. Build and check"]
    direction LR
    CI0["Jenkins"] ~~~ CI1["GitHub<br/>Actions"] ~~~ CI2["GitLab CI"] ~~~ CI3["Azure<br/>DevOps"] ~~~ CI4["SonarQube"] ~~~ CI5["Trivy"] ~~~ CI6["Snyk"] ~~~ CI7["Snyk<br/>DAST"] ~~~ CI8["Packer"]
  end
  subgraph SHIP["3. Package and deploy"]
    direction LR
    SHIP0["Docker"] ~~~ SHIP1["Helm"] ~~~ SHIP2["Argo CD"] ~~~ SHIP3["FluxCD"] ~~~ SHIP4["Ansible"] ~~~ SHIP5["Terraform"] ~~~ SHIP6["OpenTofu"] ~~~ SHIP7["Vault"]
  end
  subgraph RUN["4. Run and serve"]
    direction LR
    RUN0["Kubernetes"] ~~~ RUN1["Istio"] ~~~ RUN2["Kafka"] ~~~ RUN3["Micro-<br/>services"] ~~~ RUN4["Nginx"] ~~~ RUN5["HAProxy"] ~~~ RUN6["Apache"] ~~~ RUN7["Tomcat"] ~~~ RUN8["IIS"]
  end
  subgraph BASE["5. Infrastructure and edge"]
    direction LR
    BASE0["AWS"] ~~~ BASE1["Azure"] ~~~ BASE2["GCP"] ~~~ BASE3["OpenStack"] ~~~ BASE4["VirtualBox"] ~~~ BASE5["SSH"] ~~~ BASE6["Cloudflare"] ~~~ BASE7["Akamai"]
  end
  subgraph SEE["6. Observe and improve"]
    direction LR
    SEE0["Prometheus"] ~~~ SEE1["Grafana"] ~~~ SEE2["ELK"] ~~~ SEE3["Dynatrace"] ~~~ SEE4["Backstage"]
  end
  PLAN -- commit --> CI
  CI -- release --> SHIP
  SHIP -- roll out --> RUN
  RUN -- runs on --> BASE
  BASE -- signals --> SEE
```

## Break-and-fix labs 🔧

Something is broken. Find out why, repair it, and let a check tell you whether you did. Everything runs on your own computer, with no cloud account.

```bash
./labs/lab.sh start docker-connection-reset
```

| You see | Lab |
|---|---|
| `Connection reset by peer`, but the port is published | [Docker](./labs/docker-connection-reset/) |
| `Exited (137)` and no error in the log | [Docker](./labs/docker-exit-code-137/) |
| `No space left on device`, but no large files | [Linux](./labs/linux-disk-full-deleted-file/) |
| `502 Bad Gateway` after every deployment | [Nginx](./labs/nginx-502-after-deploy/) |
| `unable to get local issuer certificate` | [TLS](./labs/tls-missing-intermediate/) |
| `Connection refused` from a Service with running Pods | [Kubernetes](./labs/kubernetes-service-no-endpoints/) |
| `Liveness probe failed`, over and over | [Kubernetes](./labs/kubernetes-liveness-probe-restarts/) |
| `1 to destroy`, after only changing a name | [Terraform](./labs/terraform-rename-destroys-resource/) |
| `changed=4` on every run | [Ansible](./labs/ansible-changes-on-every-run/) |
| `doesn’t have label`, and the build never starts | [Jenkins](./labs/jenkins-build-stuck-in-queue/) |

## DevOps topics 🔥

We cover a wide range of DevOps topics in our content library, explore them under [**topics**](./topics/). You can also refer to [**roadmap.sh/devops**](https://roadmap.sh/devops) to see where each topic fits in the toolchain

<table>
    <tr>
        <th></th>
        <th>Item</th>
        <th>Content</th>
        <th>Docs</th>
        <th>Basics</th>
        <th>Practice</th>
    </tr>
    <tr>
        <td><img height="28" src="https://skillicons.dev/icons?i=ansible" /></td>
        <td>Ansible</td>
        <td><a href="./topics/ansible/">ansible</a></td>
        <td>📖 <a href="https://docs.ansible.com/">View</a></td>
        <td>✔️ <a href="./topics/ansible/basics/helloworld/">Explore</a></td>
        <td>🏃 <a href="./topics/ansible/practice/">Explore</a></td>
    </tr>
    <tr>
        <td><img height="28" src="https://wac-cdn.atlassian.com/dam/jcr:9567a40e-6541-4905-bf08-dfe201aa80e7/illustrations-spot-Agile.svg?cdnVersion=1946" /></td>
        <td>Agile</td>
        <td><a href="./topics/agile/">agile</a></td>
        <td>📖 <a href="https://www.atlassian.com/agile">View</a></td>
        <td>✔️ <a href="./topics/agile/README.md">Explore</a></td>
        <td>🏃 <a href="./topics/agile/practice/">Explore</a></td>
    </tr>
    <tr>
        <td><img height="28" src="https://skillicons.dev/icons?i=docker" /></td>
        <td>Docker</td>
        <td><a href="./topics/docker/">docker</a></td>
        <td>📖 <a href="https://docs.docker.com/">View</a></td>
        <td>✔️ <a href="./topics/docker/basics/">Explore</a></td>
        <td>✔️ <a href="./topics/docker/practice/">Explore</a></td>
    </tr>
    <tr>
        <td><img height="28" src="https://avatars.githubusercontent.com/u/13629408"></td>
        <td>Kubernetes (k8s)</td>
        <td><a href="./topics/k8s/">k8s</a></td>
        <td>📖 <a href="https://kubernetes.io/docs/home/">View</a></td>
        <td>✔️ <a href="./topics/k8s/basics/helloworld">Explore</a></td>
        <td>✔️ <a href="./topics/k8s/practice/">Explore</a></td>
    </tr>
    <tr>
        <td><img height="28" src="https://upload.wikimedia.org/wikipedia/commons/a/a1/Istio-bluelogo-nobackground-unframed.svg"></td>
        <td>Istio</td>
        <td><a href="./topics/istio/">istio</a></td>
        <td>📖 <a href="https://istio.io/latest/docs/">View</a></td>
        <td>✔️ <a href="https://istio.io/latest/docs/setup/getting-started/">Explore</a></td>
        <td>✔️ <a href="./topics/istio/practice/">Explore</a></td>
    </tr>
    <tr>
        <!-- <td><img  src="placeholder_logo_url"></td> -->
        <td><img height="28" src="https://skillicons.dev/icons?i=aws" /></td>
        <td>AWS</td>
        <td><a href="./topics/aws/">aws</a></td>
        <td>📖 <a href="https://docs.aws.amazon.com/">View</a></td>
        <td>✔️ <a href="https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/EC2_GetStarted.html">Explore</a></td>
        <td>✔️ <a href="./topics/aws/practice/">Explore</a></td>
    </tr>
    <tr>
        <td><img height="28" src="https://skillicons.dev/icons?i=azure" /></td>
        <td>Azure</td>
        <td><a href="./topics/azure/">azure</a></td>
        <td>📖 <a href="https://learn.microsoft.com/en-us/azure/?product=popular">View</a></td>
        <td>✔️ <a href="./topics/azure/basics/">Explore</a></td>
        <td>✔️ <a href="./topics/azure/practice/">Explore</a></td>
    </tr>
    <tr>
        <td><img height="28" src="https://helm.sh/img/helm.svg"></td>
        <td>Helm</td>
        <td><a href="./topics/helm/">helm</a></td>
        <td>📖 <a href="https://helm.sh/docs/">View</a></td>
        <td>✔️ <a href="./topics/helm/basics/">Explore</a></td>
        <td>✔️ <a href="./topics/helm/practice/">Explore</a></td>
    </tr>
    <tr>
        <td><img height="28" src="https://skillicons.dev/icons?i=jenkins" /></td>
        <td>Jenkins</td>
        <td><a href="./topics/jenkins/">jenkins</a></td>
        <td>📖 <a href="https://www.jenkins.io/doc/">View</a></td>
        <td>✔️ <a href="./topics/jenkins/basics">Explore</a></td>
        <td>✔️ <a href="./topics/jenkins/practice/">Explore</a></td>
    </tr>
    <tr>
        <td><img height="28" src="https://skillicons.dev/icons?i=terraform" /></td>
        <td>Terraform</td>
        <td><a href="./topics/terraform/">terraform</a></td>
        <td>📖 <a href="https://developer.hashicorp.com/terraform/docs">View</a></td>
        <td>✔️ <a href="./topics/terraform/basics/">Explore</a></td>
        <td>✔️ <a href="./topics/terraform/practice/">Explore</a></td>
    </tr>
    <tr>
        <td><img height="28" src="https://skillicons.dev/icons?i=bash" /></td>
        <td>Shell</td>
        <td><a href="./topics/shell/">shell</a></td>
        <td>📖 <a href="https://devdocs.io/bash/">View</a></td>
        <td>✔️ <a href="./topics/shell/basics/">Explore</a></td>
        <td>✔️ <a href="./topics/shell/practice/">Explore</a></td>
    </tr>
    <tr>
        <td><img height="28" src="https://skillicons.dev/icons?i=git" /></td>
        <td>Git</td>
        <td><a href="./topics/git/">git</a></td>
        <td>📖 <a href="https://git-scm.com/doc">View</a></td>
        <td>✔️ <a href="./topics/git/basics/">Explore</a></td>
        <td>✔️ <a href="./topics/git/practice/">Explore</a></td>
    </tr>
    <tr>
        <td><img height="28" src="https://skillicons.dev/icons?i=elasticsearch" /></td>
        <td>Elk</td>
        <td><a href="./topics/elk/">elk</a></td>
        <td>📖 <a href="https://www.elastic.co/guide/index.html">View</a></td>
        <td>✔️ <a href="./topics/elk/basics/">Explore</a></td>
        <td>✔️ <a href="./topics/elk/practice/">Explore</a></td>
    </tr>
    <tr>
        <td><img height="28" src="https://avatars.githubusercontent.com/u/30269780"></td>
        <td>ArgoCD</td>
        <td><a href="./topics/argocd/">argocd</a></td>
        <td>📖 <a href="https://argo-cd.readthedocs.io/en/stable/">View</a></td>
        <td>✔️ <a href="./topics/argocd/basics/">Explore</a></td>
        <td>✔️ <a href="./topics/argocd/practice/">Explore</a></td>
    </tr>
    <tr>
        <td><img height="28" src="https://avatars.githubusercontent.com/u/52158677?v=4"></td>
        <td>FluxCD</td>
        <td><a href="./topics/fluxcd/">fluxcd</a></td>
        <td>📖 <a href="https://fluxcd.io/docs/">View</a></td>
        <td>✔️ <a href="./topics/fluxcd/basics/">Explore</a></td>
        <td>✔️ <a href="./topics/fluxcd/practice/">Explore</a></td>
    </tr>
    <tr>
        <td><img height="28" src="https://skillicons.dev/icons?i=githubactions" /></td>
        <td>Github-Action</td>
        <td><a href="./topics/github-action/">github-action</a></td>
        <td>📖 <a href="https://docs.github.com/actions">View</a></td>
        <td>✔️ <a href="https://docs.github.com/en/actions/quickstart#creating-your-first-workflow">Explore</a></td>
        <td>🏃 <a href="./topics/github-action/practice/">Explore</a></td>
    </tr>
    <tr>
        <td><img height="28" src="https://skillicons.dev/icons?i=gitlab" /></td>
        <td>Gitlab CI</td>
        <td><a href="./topics/gitlabci/">gitlab-ci</a></td>
        <td>📖 <a href="https://docs.gitlab.com/ee/ci/">View</a></td>
        <td>✔️ <a href="https://docs.gitlab.com/ee/ci/quick_start/">Explore</a></td>
        <td>🏃 <a href="./topics/gitlabci/practice/">Explore</a></td>
    </tr>
    <tr>
        <td><img width="32" src="https://upload.wikimedia.org/wikipedia/commons/thumb/3/36/Groovy-logo.svg/1920px-Groovy-logo.svg.png"></td>
        <td>Groovy</td>
        <td><a href="./topics/groovy/">groovy</a></td>
        <td>📖 <a href="https://groovy-lang.org/documentation.html">View</a></td>
        <td>✔️ <a href="./topics/groovy/basics/">Explore</a></td>
        <td>🏃 <a href="./topics/groovy/practice/">Explore</a></td>
    </tr>
    <tr>
        <td><img height="28" src="https://skillicons.dev/icons?i=prometheus" /></td>
        <td>Prometheus</td>
        <td><a href="./topics/prometheus/">prometheus</a></td>
        <td>📖 <a href="https://prometheus.io/docs/">View</a></td>
        <td>✔️ <a href="./topics/prometheus/basics/">Explore</a></td>
        <td>🏃 <a href="./topics/prometheus/practice/">Explore</a></td>
    </tr>
    <tr>
        <td><img height="28" src="https://skillicons.dev/icons?i=py" /></td>
        <td>Python</td>
        <td><a href="./topics/python/">python</a></td>
        <td>📖 <a href="https://www.python.org/doc/">View</a></td>
        <td>✔️ <a href="./topics/python/basics/">Explore</a></td>
        <td>🏃 <a href="./topics/python/practice/">Explore</a></td>
    </tr>
    <tr>
        <td><img height="28" src="https://skillicons.dev/icons?i=openstack" /></td>
        <td>Openstack</td>
        <td><a href="./topics/openstack/">openstack</a></td>
        <td>📖 <a href="https://docs.openstack.org/">View</a></td>
        <td>✔️ <a href="./topics/openstack/basics/">Explore</a></td>
        <td>🏃 <a href="./topics/openstack/practice/">Explore</a></td>
    </tr>
    <tr>
        <td><img height="28" src="https://skillicons.dev/icons?i=azure" /></td>
        <td>Azure-DevOps</td>
        <td><a href="./topics/azuredevops/">azuredevops</a></td>
        <td>📖 <a href="https://learn.microsoft.com/en-us/azure/devops">View</a></td>
        <td>✔️ <a href="./topics/azuredevops/basics/">Explore</a></td>
        <td>✔️ <a href="./topics/azuredevops/practice/">Explore</a></td>
    </tr>
    <tr>
        <td><img height="28" src="https://skillicons.dev/icons?i=vscode" /></td>
        <td>Coding</td>
        <td><a href="./topics/coding/">coding</a></td>
        <td>📖 <a href="./topics/coding/">View</a></td>
        <td>✔️ <a href="./topics/coding/practice.md/">Explore</a></td>
        <td>🏃 <a href="./topics/coding/practice/">Explore</a></td>
    </tr>
    <tr>
        <td>📖</td>
        <td>Architecture</td>
        <td><a href="./topics/architecture/">architecture</a></td>
        <td>📖 <a href="https://github.com/tungbq/devops-basics/blob/main/topics/architecture/README.md">View</a></td>
        <td>✔️ <a href="./topics/architecture/">Explore</a></td>
        <td>🏃 <a href="./topics/architecture/practice/">Explore</a></td>
    </tr>
    <tr>
        <td><img height="28" src="https://skillicons.dev/icons?i=graphql" /></td>
        <td>Microservices</td>
        <td><a href="./topics/microservices/">microservices</a></td>
        <td>📖 <a href="https://aws.amazon.com/microservices/">View</a></td>
        <td>✔️ <a href="./topics/microservices/basics/">Explore</a></td>
        <td>🏃 <a href="./topics/microservices/practice/">Explore</a></td>
    </tr>
    <tr>
        <td><img height="28" src="https://skillicons.dev/icons?i=nginx" /></td>
        <td>Nginx</td>
        <td><a href="./topics/nginx/">nginx</a></td>
        <td>📖 <a href="https://nginx.org/en/docs/">View</a></td>
        <td>✔️ <a href="./topics/nginx/basics/">Explore</a></td>
        <td>✔️ <a href="./topics/nginx/practice/">Explore</a></td>
    </tr>
    <tr>
        <td><img width="32" src="https://cdn.jsdelivr.net/gh/devicons/devicon/icons/packer/packer-original.svg"></td>
        <td>Packer</td>
        <td><a href="./topics/packer/">packer</a></td>
        <td>📖 <a href="https://www.packer.io/">View</a></td>
        <td>✔️ <a href="./topics/packer/basics/">Explore</a></td>
        <td>🏃 <a href="./topics/packer/practice/">Explore</a></td>
    </tr>
    <tr>
        <td><img width="32" src="https://upload.wikimedia.org/wikipedia/commons/8/87/Sql_data_base_with_logo.png"></td>
        <td>SQL</td>
        <td><a href="./topics/sql/">sql</a></td>
        <td>📖 <a href="https://github.com/tungbq/devops-basics/blob/main/topics/sql/README.md">View</a></td>
        <td>✔️ <a href="./topics/sql/basics/">Explore</a></td>
        <td>✔️ <a href="./topics/sql/practice/">Explore</a></td>
    </tr>
    <tr>
        <td><img height="28" src="https://upload.wikimedia.org/wikipedia/commons/a/ab/Haproxy-logo.png" /></td>
        <td>HAProxy</td>
        <td><a href="./topics/haproxy/">haproxy</a></td>
        <td>📖 <a href="https://www.haproxy.org/">View</a></td>
        <td>✔️ <a href="./topics/haproxy/basics/">Explore</a></td>
        <td>🏃 <a href="./topics/haproxy/practice/">Explore</a></td>
    </tr>
    <tr>
        <td><img height="28" src="https://upload.wikimedia.org/wikipedia/commons/0/01/Apache_Kafka_logo.svg" /></td>
        <td>Kafka</td>
        <td><a href="./topics/kafka/">kafka</a></td>
        <td>📖 <a href="https://kafka.apache.org/">View</a></td>
        <td>✔️ <a href="./topics/kafka/basics/">Explore</a></td>
        <td>🏃 <a href="./topics/kafka/practice/">Explore</a></td>
    </tr>
    <tr>
        <td><img height="28" src="https://skillicons.dev/icons?i=cloudflare" /></td>
        <td>Cloudflare</td>
        <td><a href="./topics/cloudflare/">cloudflare</a></td>
        <td>📖 <a href="https://developers.cloudflare.com/">View</a></td>
        <td>✔️ <a href="./topics/cloudflare/basics/">Explore</a></td>
        <td>🏃 <a href="./topics/cloudflare/practice/">Explore</a></td>
    </tr>
    <tr>
        <td><img height="28" src="https://upload.wikimedia.org/wikipedia/commons/d/d5/Virtualbox_logo.png" /></td>
        <td>Virtualbox</td>
        <td><a href="./topics/virtualbox/">virtualbox</a></td>
        <td>📖 <a href="https://www.virtualbox.org/wiki/Documentation">View</a></td>
        <td>✔️ <a href="./topics/virtualbox/basics/">Explore</a></td>
        <td>🏃 <a href="./topics/virtualbox/practice/">Explore</a></td>
    </tr>
    <tr>
        <td><img height="28" src="https://avatars.githubusercontent.com/u/6412311?s=200&v=4" /></td>
        <td>Dynatrace</td>
        <td><a href="./topics/dynatrace/">dynatrace</a></td>
        <td>📖 <a href="https://docs.dynatrace.com/docs">View</a></td>
        <td>✔️ <a href="./topics/dynatrace/basics/">Explore</a></td>
        <td>✔️ <a href="./topics/dynatrace/practice/">Explore</a></td>
    </tr>
    <tr>
        <td><img height="28" src="https://skillicons.dev/icons?i=windows" /></td>
        <td>IIS</td>
        <td><a href="./topics/iis/">iis</a></td>
        <td>📖 <a href="https://learn.microsoft.com/en-us/iis/">View</a></td>
        <td>✔️ <a href="./topics/iis/basics/">Explore</a></td>
        <td>🏃 <a href="./topics/iis/practice/">Explore</a></td>
    </tr>
    <tr>
        <td><img height="28" width="32" src="https://tomcat.apache.org/res/images/tomcat.png" /></td>
        <td>Apache Tomcat</td>
        <td><a href="./topics/apachetomcat/">tomcat</a></td>
        <td>📖 <a href="https://tomcat.apache.org/">View</a></td>
        <td>✔️ <a href="./topics/apachetomcat/basics/">Explore</a></td>
        <td>✔️ <a href="./topics/apachetomcat/practice/">Explore</a></td>
    </tr>
    <tr>
        <td><img width="32" src="https://www.apache.org/logos/res/httpd/default.png" /></td>
        <td>Apache HTTPD</td>
        <td><a href="./topics/apache-httpd/">httpd</a></td>
        <td>📖 <a href="https://httpd.apache.org/">View</a></td>
        <td>✔️ <a href="./topics/apache-httpd/basics/">Explore</a></td>
        <td>✔️ <a href="./topics/apache-httpd/practice/">Explore</a></td>
    </tr>
    <tr>
        <td><img height="28" width="32" src="https://cdn.worldvectorlogo.com/logos/snyk.svg" /></td>
        <td>Snyk</td>
        <td><a href="./topics/snyk/">snyk</a></td>
        <td>📖 <a href="https://snyk.io/">View</a></td>
        <td>🏃 <a href="./topics/snyk/basics/">Explore</a></td>
        <td>🏃 <a href="./topics/snyk/practice/">Explore</a></td>
    </tr>
    <tr>
        <td><img height="28" width="32" src="https://upload.wikimedia.org/wikipedia/commons/1/15/Akamai_Technologies%2C_Inc._Logo.png" /></td>
        <td>Akamai</td>
        <td><a href="./topics/akamai/">akamai</a></td>
        <td>📖 <a href="https://techdocs.akamai.com">View</a></td>
        <td>🏃 <a href="./topics/akamai/basics">Explore</a></td>
        <td>✔️ <a href="./topics/akamai/practice/">Explore</a></td>
    </tr>
    <tr>
        <td><img height="28" width="32" src="https://cdn.worldvectorlogo.com/logos/snyk.svg" /></td>
        <td>Snyk DAST</td>
        <td><a href="./topics/snykdast/">snykdast</a></td>
        <td>📖 <a href="https://snyk.io/product/dast-api-web/">View</a></td>
        <td>✔️ <a href="https://help.probely.com/en/articles/9385585-getting-started-with-snyk-api-web">Explore</a></td>
        <td>✔️ <a href="./topics/snykdast/practice/">Explore</a></td>
    </tr>
    <tr>
        <td><img height="28" width="32" src="https://assets-eu-01.kc-usercontent.com/ef593040-b591-0198-9506-ed88b30bc023/8e59bcad-6e39-41dc-abd9-a0e251e8d63f/Sonar%20%282%29.svg?w=128&h=32&dpr=1&fit=crop&q=80" /></td>
        <td>SonarQube</td>
        <td><a href="./topics/sonarqube/">sonarqube</a></td>
        <td>📖 <a href="https://docs.sonarsource.com/sonarqube-server/latest/">View</a></td>
        <td>✔️ <a href="./topics/sonarqube/basics/">Explore</a></td>
        <td>✔️ <a href="./topics/sonarqube/practice/">Explore</a></td>
    </tr>
    <tr>
        <td><img height="28" src="https://skillicons.dev/icons?i=grafana" /></td>
        <td>Grafana</td>
        <td><a href="./topics/grafana/">grafana</a></td>
        <td>📖 <a href="https://grafana.com/docs/">View</a></td>
        <td>✔️ <a href="./topics/grafana/basics/helloworld/">Explore</a></td>
        <td>🏃 <a href="./topics/grafana/practice/">Explore</a></td>
    </tr>
    <tr>
        <td><img height="28" src="https://cdn.jsdelivr.net/gh/devicons/devicon/icons/vault/vault-original.svg" /></td>
        <td>Vault</td>
        <td><a href="./topics/vault/">vault</a></td>
        <td>📖 <a href="https://developer.hashicorp.com/vault/docs">View</a></td>
        <td>✔️ <a href="./topics/vault/basics/">Explore</a></td>
        <td>🏃 <a href="./topics/vault/practice/">Explore</a></td>
    </tr>
    <tr>
        <td><img height="28" src="https://raw.githubusercontent.com/opentofu/brand-artifacts/main/full/transparent/SVG/on-dark.svg" /></td>
        <td>OpenTofu</td>
        <td><a href="./topics/opentofu/">opentofu</a></td>
        <td>📖 <a href="https://opentofu.org/docs/">View</a></td>
        <td>✔️ <a href="./topics/opentofu/basics/">Explore</a></td>
        <td>🏃 <a href="./topics/opentofu/practice/">Explore</a></td>
    </tr>
    <tr>
        <td><img height="28" src="https://raw.githubusercontent.com/aquasecurity/trivy/main/docs/imgs/logo.png" /></td>
        <td>Trivy</td>
        <td><a href="./topics/trivy/">trivy</a></td>
        <td>📖 <a href="https://trivy.dev/latest/docs/">View</a></td>
        <td>✔️ <a href="./topics/trivy/basics/">Explore</a></td>
        <td>🏃 <a href="./topics/trivy/practice/">Explore</a></td>
    </tr>
    <tr>
        <td><img height="28" src="https://skillicons.dev/icons?i=gcp" /></td>
        <td>GCP</td>
        <td><a href="./topics/gcp/">gcp</a></td>
        <td>📖 <a href="https://cloud.google.com/docs">View</a></td>
        <td>✔️ <a href="./topics/gcp/basics/">Explore</a></td>
        <td>🏃 <a href="./topics/gcp/practice/">Explore</a></td>
    </tr>
    <tr>
        <td><img height="28" src="https://avatars.githubusercontent.com/u/72526453?v=4"></td>
        <td>Backstage</td>
        <td><a href="./topics/backstage/">backstage</a></td>
        <td>📖 <a href="https://backstage.io/docs/">View</a></td>
        <td>✔️ <a href="./topics/backstage/basics/">Explore</a></td>
        <td>🏃 <a href="./topics/backstage/practice/">Explore</a></td>
    </tr>
    <tr>
        <td>📖</td>
        <td>SSH</td>
        <td><a href="./topics/ssh/">ssh</a></td>
        <td>📖 <a href="https://www.openssh.com/">View</a></td>
        <td>✔️ <a href="./topics/ssh/basics/">Explore</a></td>
        <td>🏃 <a href="./topics/ssh/practice/">Explore</a></td>
    </tr>
</table>

- And **more upcoming topics...⏩** you can star/follow this repository to get more up-to-dated content ⭐
- See the [**Roadmap**](./ROADMAP.md) for planned topics and upcoming improvements
- For additional resources to practice these tools, visit: [**devops-project**](https://github.com/tungbq/devops-project)

## Extra content (from other repos) :arrow_upper_right:

| Item                   | Link                                                                          |
| :--------------------- | :---------------------------------------------------------------------------- |
| The DevOps Hub         | ☁️ [TheDevOpsHub](https://github.com/TheDevOpsHub)                            |
| devops-practice        | 👷 [devops-practice](https://github.com/tungbq/devops-practice)               |
| devops-project         | 🏗️ [devops-project](https://github.com/tungbq/devops-project)                 |
| 90DaysOfDevOps         | 📆 [90DaysOfDevOps](https://github.com/MichaelCade/90DaysOfDevOps)            |
| Container Labs         | 🐳 [container-labs](https://github.com/TheDevOpsHub/container-labs)           |
| python                 | 🐍 [python-examples](https://github.com/tungbq/python-examples)               |
| aws-lab-with-terraform | ☁️ [aws-lab-with-terraform](https://github.com/tungbq/aws-lab-with-terraform) |
| AWS-LearningResource   | 🧰 [AWS-LearningResource](https://github.com/tungbq/AWS-LearningResource)     |
| bookmarks              | 🔖 [bookmarks](https://github.com/tungbq/bookmarks)                           |
| devops-exercises       | 📚 [devops-exercises](https://github.com/bregman-arie/devops-exercises)       |
| devops-resources       | 🔗 [devops-resources](https://github.com/bregman-arie/devops-resources)       |
| howtheydevops          | ❔ [howtheydevops](https://github.com/bregman-arie/howtheydevops)             |
| devops-dockerfiles     | 🏗️ [devops-dockerfiles](https://github.com/tungbq/devops-dockerfiles)         |

## Contributing

- See: [CONTRIBUTING.md](./CONTRIBUTING.md)
- If you find this repository helpful, kindly consider showing your appreciation by giving it a star ⭐ Thanks! 💖
- Looking for the issue to work on? Check the list of our open issues [**good first issue**](https://github.com/tungbq/devops-basics/issues?q=is%3Aissue+is%3Aopen+label%3A%22good+first+issue%22)
- Feel free to open a new issue if you want to request more content about DevOps

## Contributors

Thank you all for your contributions! 💖

<a href="https://github.com/tungbq/devops-basics/graphs/contributors">
  <img src="https://contrib.rocks/image?repo=tungbq/devops-basics" />
</a>

## Star History ⭐

[![Star History Chart](https://api.star-history.com/svg?repos=tungbq/devops-basics&type=Timeline)](https://star-history.com/#tungbq/devops-basics&Timeline)

