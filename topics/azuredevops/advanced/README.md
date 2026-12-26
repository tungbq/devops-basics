# Azure Pipelines beyond the basics

A multi-stage pipeline with templates, conditions, an artifact and environments.

| File | Role |
|---|---|
| [azure-pipelines.yml](./azure-pipelines.yml) | The stages: Build, Staging, Production |
| [templates/build-job.yml](./templates/build-job.yml) | Build, test and publish the artifact |
| [templates/deploy-job.yml](./templates/deploy-job.yml) | Deploy the artifact to one environment |

## Run it

You need an Azure DevOps organization and a project. New organizations may have to request the free hosted agents first.

1. Copy this folder to the root of a repository in your project (or on GitHub).
2. In **Pipelines**, select **New pipeline**, choose the repository, then **Existing Azure Pipelines YAML file**.
3. Run it. The `staging` and `production` environments are created on the first run. If the run asks for permission to use them, allow it.

## What to try

- **Approval:** open **Pipelines > Environments > production > Approvals and checks** and add yourself. The next run waits before Production.
- **Pull request:** open one against `main`. Build runs; the deploy stages are skipped.
- **Templates:** add a `test` environment by adding it to `values` in the deploy template and adding one more stage.

## Reference

- [YAML schema](https://learn.microsoft.com/en-us/azure/devops/pipelines/yaml-schema/)
- [Templates](https://learn.microsoft.com/en-us/azure/devops/pipelines/process/templates)
- [Environments and approvals](https://learn.microsoft.com/en-us/azure/devops/pipelines/process/environments)
