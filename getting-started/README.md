# Learn DevOps with one app: from your laptop to a monitored cluster

Take one small app through everything a DevOps team does with it. You put it in Git, pack it, check it, release it, break it, and get an alarm when it is down. Everything runs on your own computer, free, with no cloud account.

```mermaid
flowchart LR
  G[1. Git] --> D[2. Docker] --> C[3. Checks] --> P[4. Pipeline]
  P --> K[5. Kubernetes] --> R[6. Release] --> H[7. Helm] --> M[8. Monitoring]
```

## The eight steps

| Step | What you do | What you can say afterwards |
| :-- | :-- | :-- |
| [1. Git](./01-git.md) | Write the app, test it, and undo a mistake | "I can always go back to a version that works" |
| [2. Docker](./02-docker.md) | Pack the app so it runs the same everywhere | "It is not only working on my machine" |
| [3. Checks](./03-checks.md) | Catch a bug and an unsafe package with one command | "Broken code does not get past me" |
| [4. Pipeline](./04-pipeline.md) | Let GitHub run the checks on every change | "Nobody can forget to run the tests" |
| [5. Kubernetes](./05-kubernetes.md) | Run two copies, kill one, and watch it come back | "One crash does not wake me up" |
| [6. Release](./06-release.md) | Release while people visit, then survive a bad release | "We can release on a Friday" |
| [7. Helm](./07-helm.md) | Create a test and a live environment from one template | "What we tested is what goes live" |
| [8. Monitoring](./08-monitoring.md) | Count visits, stop the app, and see the alarm | "We know it before our users tell us" |

Do them in order. Each step uses what you built in the one before.

## What you need

| Tool | For steps | Check that it works |
| :-- | :-- | :-- |
| [Git](https://git-scm.com/downloads), [Python 3](https://www.python.org/downloads/), `curl` | all | `git --version && python3 --version` |
| [Docker](https://docs.docker.com/get-started/get-docker/) | 2 to 8 | `docker run --rm hello-world` |
| [kind](https://kind.sigs.k8s.io/docs/user/quick-start/#installation), [kubectl](https://kubernetes.io/docs/tasks/tools/) | 5 to 8 | `kind version && kubectl version --client` |
| [Helm](https://helm.sh/docs/intro/install/) | 7 and 8 | `helm version` |

Linux, macOS, or Windows with [WSL](https://learn.microsoft.com/windows/wsl/install). About 8 GB of memory is comfortable. Ports 8080 to 8083 must be free.

You do not need to know any of these tools yet. You should be able to open a terminal and copy a command.

## How the steps work

- Copy each block and run it. Then compare with the text below it
- **Check** blocks print nothing or a short answer when all is well, and an error when something is missing
- Try to explain every command to yourself before you go on. That is where the learning happens
- The same commands run automatically on a clean machine every week. If one fails for you, [tell us](https://github.com/tungbq/devops-basics/issues/new/choose)

**[Start with step 1: Git](./01-git.md)**

## New to the word DevOps?

One team builds an app **and** keeps it running, instead of one team throwing it over the wall to another. Small changes go live often, machines do the boring checks, and everybody sees how the app is doing. The tools on this path exist for that. They are not the goal.

More views: [AWS](https://aws.amazon.com/devops/what-is-devops/), [Microsoft](https://learn.microsoft.com/en-us/devops/what-is-devops), [Atlassian](https://www.atlassian.com/devops). For the big picture of all tools, see the [roadmap.sh DevOps roadmap](https://roadmap.sh/devops).
