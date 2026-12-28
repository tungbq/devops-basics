# GitLab CI basics

[.gitlab-ci.yml](https://github.com/tungbq/devops-basics/blob/main/topics/gitlabci/basics/.gitlab-ci.yml) is a pipeline with three stages: `build`, `test` with two jobs running at the same time, and `deploy`. The jobs only print messages, so it is safe to run.

1. Create a project on GitLab.
2. Add the file to the root of the repository and push.
3. Open **Build > Pipelines** to watch the stages.

Next: [advanced](../advanced/).
