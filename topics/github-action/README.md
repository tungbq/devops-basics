# GitHub Actions

GitHub Actions runs your scripts when something happens in a repository: tests for every pull request, a release for every tag, a cleanup every night.

<!-- tested -->

## In short

You put a YAML file into `.github/workflows/`. GitHub reads it, starts a fresh computer (a **runner**) for every job, runs your steps, and shows the result on the pull request. There is no server to install.

```mermaid
flowchart LR
  E[Event: push, pull request, schedule] --> W[Workflow YAML]
  W --> J1[Job: test] --> J2[Job: package] --> J3[Job: deploy]
  J1 -. runs on .-> R[Runner]
  J2 --> A[(Artifacts and cache)]
```

| Word | Meaning |
| :-- | :-- |
| **Workflow** | One YAML file, started by one or more events |
| **Job** | Steps that run on one runner. Jobs run at the same time, unless `needs` puts them in order |
| **Step** | A shell command (`run`) or a ready-made **action** (`uses`) |
| **Artifact** | Files that you keep from a run, or hand to the next job |
| **Environment** | A target such as `production`, with its own secrets and people who must approve |

## Try it

You need Docker for this check, and no GitHub account. Write a workflow:

```bash
rm -rf /tmp/actions-lesson && mkdir -p /tmp/actions-lesson/.github/workflows && cd /tmp/actions-lesson
cat > .github/workflows/test.yml <<'YAML'
name: Test

on:
  pull_request:
  push:
    branches: [main]

permissions:
  contents: read

concurrency: # a new push stops the old run
  group: test-${{ github.ref }}
  cancel-in-progress: true

jobs:
  test:
    runs-on: ubuntu-latest
    timeout-minutes: 10
    steps:
      - uses: actions/checkout@v7
      - run: ./test.sh
YAML
```

[actionlint](https://github.com/rhysd/actionlint) finds mistakes before you push. It prints nothing when all is well:

```bash
docker run --rm -v "$PWD:/repo:ro" -w /repo rhysd/actionlint:1.7.12 .github/workflows/test.yml
```

Now make a typical mistake and look at the message:

```bash
sed 's/github.ref /github.reff /; s/ubuntu-latest/ubuntu-newest/' .github/workflows/test.yml > .github/workflows/wrong.yml
docker run --rm -v "$PWD:/repo:ro" -w /repo rhysd/actionlint:1.7.12 .github/workflows/wrong.yml || echo "Found before GitHub did"
```

To see it run, copy the file into a repository of your own, add a `test.sh`, and open a pull request.

## Commands for every day

The [GitHub CLI](https://cli.github.com/) saves many clicks:

```sh
gh run list --branch my-change      # the last runs
gh run watch                        # follow a run
gh run view --log-failed            # only the output of what failed
gh run rerun --failed               # run only the failed jobs again
gh workflow run deploy.yml          # start one by hand (needs workflow_dispatch)
gh secret set API_KEY               # asks for the value, so it is not in your history
```

## Mistakes that hurt

| Mistake | What happens | Better |
| :-- | :-- | :-- |
| No `permissions` | Depending on your settings, the token may change your repository. A bad action can use that | `contents: read` at the top, more only for the job that needs it |
| `${{ github.event.pull_request.title }}` inside `run` | A stranger writes shell commands into a title, and you run them | Put it into `env`, and use `"$TITLE"` |
| Actions from strangers with a tag, `@v1` | The tag can point to other code tomorrow | Pin the full commit, and let Dependabot update it |
| Cloud passwords stored as secrets | They live for years, and leak one day | [Sign in with OpenID Connect](https://docs.github.com/en/actions/concepts/security/openid-connect), without a stored password |
| Long scripts inside the YAML | You can only test them by pushing | A script in the repository that also runs on your laptop |
| No `timeout-minutes` | A job that hangs runs for up to six hours | 10 or 20 minutes |

## Learn more

- **Do it with a real app:** [step 4 of the learning path](../../getting-started/04-pipeline.md)
- **Exercises with solutions:** [matrix, artifacts, script injection, reusable workflows](./practice/README.md)
- **More examples:** [hello world](./basics/README.md), [awesome-workflow](https://github.com/tungbq/awesome-workflow)
- **Compare:** [GitLab CI](../gitlabci/README.md), [Jenkins](../jenkins/README.md), [Azure DevOps](../azuredevops/README.md)
- **Official:** [quickstart](https://docs.github.com/en/actions/get-started/quickstart), [workflow syntax](https://docs.github.com/en/actions/reference/workflows-and-actions/workflow-syntax), [secure use](https://docs.github.com/en/actions/reference/security/secure-use)
- **Book:** _Learning GitHub Actions_ by Brent Laster (O'Reilly)
