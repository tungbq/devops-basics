# GitLab CI practice

Write pipelines and run them on your machine, without a GitLab server.

**You need:** Node.js 20 or newer, `git`, `rsync` and [gitlab-ci-local](https://github.com/firecow/gitlab-ci-local) (`npm install -g gitlab-ci-local`). The jobs have no `image`, so they run in your shell.

```bash
mkdir -p /tmp/gitlab-practice && cd /tmp/gitlab-practice
git init -q -b main && git config user.name Practice && git config user.email practice@example.com
git commit -q --allow-empty -m start
git remote add origin https://gitlab.com/practice/demo.git   # only used to fill CI variables
```

## Exercise 1: Stages (beginner)

Create a `build` job and a `test` job that runs after it.

<details markdown="1">
<summary>Solution</summary>

```bash
cat > .gitlab-ci.yml <<'YAML'
stages: [build, test]
build-app:
  stage: build
  script:
    - echo "compiled" > app.txt
  artifacts:
    paths: [app.txt]
test-app:
  stage: test
  script:
    - grep compiled app.txt
YAML
gitlab-ci-local | tee run.log
```

</details>

**Check:**

```bash
grep -E 'PASS.*test-app' run.log
```

## Exercise 2: Variables (beginner)

Print an environment name that defaults to `dev` and can be changed for one run.

<details markdown="1">
<summary>Solution</summary>

```bash
cat > .gitlab-ci.yml <<'YAML'
variables:
  DEPLOY_ENV: dev
show:
  script:
    - echo "environment is $DEPLOY_ENV"
YAML
gitlab-ci-local --variable DEPLOY_ENV=prod show | tee vars.log
```

</details>

**Check:**

```bash
grep 'environment is prod' vars.log
```

## Exercise 3: Run only on main (intermediate)

A `deploy` job must exist on `main` and not on other branches.

<details markdown="1">
<summary>Solution</summary>

```bash
cat > .gitlab-ci.yml <<'YAML'
test:
  script:
    - echo testing
deploy:
  script:
    - echo deploying
  rules:
    - if: $CI_COMMIT_BRANCH == $CI_DEFAULT_BRANCH
YAML
gitlab-ci-local --list > on-main.txt
git switch -q -c feature
gitlab-ci-local --list > on-feature.txt
git switch -q main
```

</details>

**Check:**

```bash
grep deploy on-main.txt && ! grep deploy on-feature.txt
```

## Exercise 4: Reuse configuration (intermediate)

Two jobs share the same setup. Write it once.

<details markdown="1">
<summary>Solution</summary>

```bash
cat > .gitlab-ci.yml <<'YAML'
.common:
  before_script:
    - echo "setting up"
unit:
  extends: .common
  script:
    - echo unit
lint:
  extends: .common
  script:
    - echo lint
YAML
gitlab-ci-local | tee extends.log
```

</details>

**Check:**

```bash
test "$(grep -c '> setting up' extends.log)" -eq 2
```

## Exercise 5: Skip waiting with needs (advanced)

Let `deploy-docs` start as soon as `build-docs` finishes, even while slow tests are still running.

<details markdown="1">
<summary>Solution</summary>

```bash
cat > .gitlab-ci.yml <<'YAML'
stages: [build, test, deploy]
build-docs:
  stage: build
  script: [echo docs]
slow-test:
  stage: test
  script: [sleep 5, echo slow done]
deploy-docs:
  stage: deploy
  needs: [build-docs]
  script: [echo docs published]
YAML
gitlab-ci-local | tee needs.log
```

</details>

**Check:** the docs are published before the slow test ends.

```bash
test "$(grep -n '> docs published' needs.log | cut -d: -f1)" -lt "$(grep -n '> slow done' needs.log | cut -d: -f1)"
```

## Clean up

```bash
cd /tmp && rm -rf /tmp/gitlab-practice
```

## Go further

- [CI/CD YAML reference](https://docs.gitlab.com/ee/ci/yaml/)
