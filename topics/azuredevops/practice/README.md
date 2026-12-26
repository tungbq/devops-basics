# Azure DevOps pipeline practice

Write Azure Pipelines YAML, from one job to staged deployments.

> **Not verified:** these pipelines need an Azure DevOps organization, so our tests have not run them. If something has changed, please open an issue.

**You need:** an [Azure DevOps](https://dev.azure.com/) organization with a Git repository. Save each solution as `azure-pipelines.yml`, create a pipeline for it and run it. New organizations may have to request the free hosted agents.

## Exercise 1: First pipeline (beginner)

Run a command on every push to `main`.

<details markdown="1">
<summary>Solution</summary>

```yaml
trigger: [main]
pool:
  vmImage: ubuntu-latest
steps:
  - script: echo "hello from $(Build.SourceBranchName)"
```

</details>

**Check:** the log prints the branch name.

## Exercise 2: Variables and parameters (beginner)

Let whoever starts the run choose `dev` or `prod`.

<details markdown="1">
<summary>Solution</summary>

```yaml
parameters:
  - name: environment
    type: string
    values: [dev, prod]
    default: dev
pool:
  vmImage: ubuntu-latest
steps:
  - script: echo "deploying to ${{ parameters.environment }}"
```

</details>

**Check:** the run dialog offers both values.

## Exercise 3: Stages and artifacts (intermediate)

Publish a file in one stage and use it in the next.

<details markdown="1">
<summary>Solution</summary>

```yaml
trigger: [main]
pool:
  vmImage: ubuntu-latest
stages:
  - stage: Package
    jobs:
      - job: package
        steps:
          - script: echo v1 > $(Build.ArtifactStagingDirectory)/version.txt
          - publish: $(Build.ArtifactStagingDirectory)
            artifact: release
  - stage: Verify
    dependsOn: Package
    jobs:
      - job: verify
        steps:
          - download: current
            artifact: release
          - script: grep v1 $(Pipeline.Workspace)/release/version.txt
```

</details>

**Check:** `Verify` starts after `Package` and passes.

## Exercise 4: Templates (intermediate)

Share the same test steps between two jobs.

<details markdown="1">
<summary>Solution</summary>

`test-steps.yml`:

```yaml
parameters:
  - name: suite
    type: string
steps:
  - script: echo "running ${{ parameters.suite }} tests"
```

`azure-pipelines.yml`:

```yaml
pool:
  vmImage: ubuntu-latest
jobs:
  - job: unit
    steps:
      - template: test-steps.yml
        parameters: {suite: unit}
  - job: api
    steps:
      - template: test-steps.yml
        parameters: {suite: api}
```

</details>

**Check:** each job prints its own suite name.

## Exercise 5: Approval before production (advanced)

<details markdown="1">
<summary>Solution</summary>

Under **Pipelines > Environments**, create `production` and add an approval check. Then deploy to it:

```yaml
pool:
  vmImage: ubuntu-latest
stages:
  - stage: Production
    jobs:
      - deployment: deploy
        environment: production
        strategy:
          runOnce:
            deploy:
              steps:
                - script: echo "deploying"
```

</details>

**Check:** the run waits until someone approves it.

## Go further

### Resources

- Azure Pipelines YAML examples: https://github.com/microsoft/azure-pipelines-yaml
- Build, test, and deploy .NET Core apps: https://learn.microsoft.com/en-us/azure/devops/pipelines/ecosystems/dotnet-core?view=azure-devops&tabs=yaml-editor
- Deploy to Azure services: https://learn.microsoft.com/en-us/azure/devops/pipelines/overview-azure?view=azure-devops&source=recommendations
- Setup self-hosted Windows agents: https://learn.microsoft.com/en-us/azure/devops/pipelines/agents/windows-agent?view=azure-devops&tabs=IP-V4

### Practice project

- [Azure DevOps web app deployment](./azure-webapp-deploy/README.md) - Build a simple Node.js app and deploy it to Azure App Service with Azure Pipelines.
