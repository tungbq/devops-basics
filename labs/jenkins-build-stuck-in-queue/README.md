# Jenkins build stays in the queue: doesn’t have label

Last night the team replaced the old build machine. Since then, nobody can deploy. The job does not fail, it just never starts.

**Level:** beginner. **You need:** Docker, curl and a browser.

## Start

```bash
./labs/lab.sh start jenkins-build-stuck-in-queue
```

Open <http://localhost:18110>. No login is needed. The build queue on the left shows:

```text
deploy-shop
(pending—‘Jenkins’ doesn’t have label ‘docker-agent’)
```

## Your task

Get a build of `deploy-shop` to pass. You can do everything in the browser.

When you think it is fixed, go back to the main folder of the repository and run:

```bash
./labs/lab.sh check jenkins-build-stuck-in-queue
```

## Hints

<details markdown="1">
<summary>Hint 1</summary>

Jenkins only runs a job on a machine with the label the job asks for. Which label does the job want? Look at **Configure** in the job, at "Restrict where this project can be run".

</details>

<details markdown="1">
<summary>Hint 2</summary>

Which labels does the new machine have? Go to **Manage Jenkins**, **Nodes**, **Built-In Node**.

</details>

## Solution

<details markdown="1">
<summary>Show the cause and the fix</summary>

### Cause

The job asks for a machine with the label `docker-agent`. The old machine had it. The new one has the labels `linux` and `docker`. No machine matches, so Jenkins waits, and it would wait forever.

### Fix

Two ways work. Choose by asking which name is right for the future:

- In the job, change "Restrict where this project can be run" to `docker`
- Or give the new machine the extra label `docker-agent`. That is quicker when many jobs use the old name

The waiting build starts by itself.

To let the lab apply this fix for you: `./labs/lab.sh solve jenkins-build-stuck-in-queue`

### How to avoid it

- Name labels after what a machine can do (`docker`, `linux`), not after one machine
- Manage machines and labels as code with the Configuration as Code plugin, so a new machine gets the same labels
- Get a warning when a build waits longer than a few minutes. A stuck job sends no failure mail
- For real work, do not run builds on the built-in node. This lab does it to stay small

</details>

## Clean up

```bash
./labs/lab.sh stop jenkins-build-stuck-in-queue
```

Read more: [Using Jenkins agents](https://www.jenkins.io/doc/book/using/using-agents/) · [Jenkins topic](../../topics/jenkins/README.md)
