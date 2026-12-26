# Jenkins beyond the basics

Jenkins set up entirely from files, with a pipeline that uses parameters, parallel stages, a manual approval and post actions.

| File | Role |
|---|---|
| [Dockerfile](./Dockerfile) | Jenkins with its plugins baked in |
| [casc.yaml](./casc.yaml) | Users, security and the job, as code (JCasC and Job DSL) |
| [Jenkinsfile](./Jenkinsfile) | The declarative pipeline |

## Start

The first start downloads Jenkins and its plugins, which takes a few minutes.

```bash
cd topics/jenkins/advanced
docker compose up -d --build
```

Open http://localhost:8085 and sign in with `admin` / `admin`. The `demo` job is already there.

## 1. Run the pipeline

Open `demo` and select **Build Now**. The first run also registers the parameters, so the button then becomes **Build with Parameters**.

`Unit` and `Lint` run at the same time, and `out/app.txt` is archived with the build.

## 2. Use the parameters

Run it again with `RUN_SLOW_TESTS` ticked. The `Slow` stage now runs next to the other two.

## 3. Manual approval

Run with `ENVIRONMENT` set to `prod`. The pipeline pauses at `Approve` until you select **Proceed**, and gives up after 5 minutes.

## 4. Change the pipeline

Edit `Jenkinsfile`, then recreate the container so the job is loaded again:

```bash
docker compose up -d --force-recreate
```

In a real project the `Jenkinsfile` lives in the application's Git repository, and the job reads it from there.

## Try next

- Add a `post { failure { ... } }` block, then make `Lint` fail with `sh 'exit 1'`.
- Move the deploy step into a [shared library](https://www.jenkins.io/doc/book/pipeline/shared-libraries/).
- Run builds on a separate agent and set `numExecutors: 0`.

## Clean up

```bash
docker compose down -v
```

## Reference

- [Pipeline syntax](https://www.jenkins.io/doc/book/pipeline/syntax/)
- [Configuration as Code plugin](https://plugins.jenkins.io/configuration-as-code/)
- [Job DSL plugin](https://plugins.jenkins.io/job-dsl/)
