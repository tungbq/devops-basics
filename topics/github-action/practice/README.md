# GitHub Actions practice

Write real workflows and validate them on your machine before pushing.

**You need:** Docker. [actionlint](https://github.com/rhysd/actionlint) checks each workflow. To see them run, push the files to a repository of your own.

```bash
mkdir -p /tmp/actions-practice/.github/workflows && cd /tmp/actions-practice
git init -q .
lint() { docker run --rm -v "$PWD:/repo:ro" -w /repo rhysd/actionlint:1.7.7 -color=false "$@"; }
```

## Exercise 1: Run tests on every pull request (beginner)

Write `ci.yml` that checks out the code and runs `make test`.

<details markdown="1">
<summary>Solution</summary>

```bash
cat > .github/workflows/ci.yml <<'YAML'
name: CI
on:
  pull_request:
    branches: [main]
permissions:
  contents: read
jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - run: make test
YAML
```

</details>

**Check:**

```bash
lint .github/workflows/ci.yml
```

## Exercise 2: Matrix (beginner)

Test on Python 3.11, 3.12 and 3.13.

<details markdown="1">
<summary>Solution</summary>

```bash
cat > .github/workflows/matrix.yml <<'YAML'
name: Matrix
on: [push]
permissions:
  contents: read
jobs:
  test:
    runs-on: ubuntu-latest
    strategy:
      fail-fast: false
      matrix:
        python: ["3.11", "3.12", "3.13"]
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-python@v5
        with:
          python-version: ${{ matrix.python }}
      - run: python --version
YAML
```

</details>

**Check:**

```bash
lint .github/workflows/matrix.yml && grep 'matrix.python' .github/workflows/matrix.yml
```

## Exercise 3: Artifacts between jobs (intermediate)

Produce a file in one job and use it in a second job.

<details markdown="1">
<summary>Solution</summary>

```bash
cat > .github/workflows/package.yml <<'YAML'
name: Package
on: [push]
permissions:
  contents: read
jobs:
  package:
    runs-on: ubuntu-latest
    steps:
      - run: mkdir out && echo "v1" > out/version.txt
      - uses: actions/upload-artifact@v4
        with:
          name: release
          path: out/
  verify:
    needs: package
    runs-on: ubuntu-latest
    steps:
      - uses: actions/download-artifact@v4
        with:
          name: release
      - run: grep v1 version.txt
YAML
```

</details>

**Check:**

```bash
lint .github/workflows/package.yml && grep 'needs: package' .github/workflows/package.yml
```

## Exercise 4: Fix a script injection (intermediate)

This workflow lets a pull request title run commands on your runner. Fix it.

```bash
cat > .github/workflows/greet.yml <<'YAML'
name: Greet
on: [pull_request]
jobs:
  greet:
    runs-on: ubuntu-latest
    steps:
      - run: echo "Thanks for ${{ github.event.pull_request.title }}"
YAML
lint .github/workflows/greet.yml || true
```

<details markdown="1">
<summary>Solution</summary>

Pass untrusted text through an environment variable, so the shell treats it as data.

```bash
cat > .github/workflows/greet.yml <<'YAML'
name: Greet
on: [pull_request]
permissions:
  contents: read
jobs:
  greet:
    runs-on: ubuntu-latest
    steps:
      - env:
          TITLE: ${{ github.event.pull_request.title }}
        run: echo "Thanks for $TITLE"
YAML
```

</details>

**Check:**

```bash
lint .github/workflows/greet.yml
```

## Exercise 5: Reusable workflow (advanced)

Define a deploy workflow once and call it for `staging` and then `production`.

<details markdown="1">
<summary>Solution</summary>

```bash
cat > .github/workflows/deploy.yml <<'YAML'
name: Deploy
on:
  workflow_call:
    inputs:
      environment:
        required: true
        type: string
permissions:
  contents: read
jobs:
  deploy:
    runs-on: ubuntu-latest
    environment: ${{ inputs.environment }}
    steps:
      - env:
          TARGET_ENV: ${{ inputs.environment }}
        run: echo "deploying to $TARGET_ENV"
YAML
cat > .github/workflows/release.yml <<'YAML'
name: Release
on:
  push:
    tags: ["v*"]
permissions:
  contents: read
jobs:
  staging:
    uses: ./.github/workflows/deploy.yml
    with:
      environment: staging
  production:
    needs: staging
    uses: ./.github/workflows/deploy.yml
    with:
      environment: production
YAML
```

</details>

**Check:**

```bash
lint
```

## Clean up

```bash
cd /tmp && rm -rf /tmp/actions-practice
```

## Go further

- [Security hardening for GitHub Actions](https://docs.github.com/en/actions/security-for-github-actions/security-guides/security-hardening-for-github-actions)
- [Reusing workflows](https://docs.github.com/en/actions/sharing-automations/reusing-workflows)
