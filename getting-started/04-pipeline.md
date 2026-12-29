# Step 4: Let GitHub run the checks on every change

Your check works when you remember to run it. A **pipeline** runs it on a clean computer for every change, by everybody, every time. This is called continuous integration, or CI.

## Describe the pipeline

GitHub Actions reads files in `.github/workflows`:

```bash
cd ~/devops-path
mkdir -p .github/workflows
cat > .github/workflows/check.yml <<'YAML'
name: Check

on:
  pull_request:
  push:
    branches: [main]
  schedule:
    - cron: "0 6 * * 1" # every Monday, because new security holes are found every week

permissions:
  contents: read

jobs:
  check:
    runs-on: ubuntu-latest
    timeout-minutes: 10
    steps:
      - uses: actions/checkout@v7
      - run: ./check.sh
YAML
```

| Part | Meaning |
| :-- | :-- |
| `on` | When it runs: for every pull request, on `main`, and every Monday |
| `permissions` | The pipeline may read the code, and nothing else |
| `runs-on` | A new, empty computer for every run |
| `steps` | Get the code, then run the same command you use |

The pipeline only calls `check.sh`. When it fails, you can run the same script at home and see the same error. Long scripts inside the YAML file cannot be tried that way.

**Check:** a tool finds typing errors before GitHub does. It prints nothing when the file is right.

```bash
docker run --rm -v "$PWD:/repo:ro" -w /repo rhysd/actionlint:1.7.12
git add .github
git commit -m "ci: run the checks on every change"
```

## Try it on GitHub

You need a free [GitHub account](https://github.com/signup) for this part. You can also do it later, the next steps do not need it.

1. Create an empty repository called `devops-path` on [github.com/new](https://github.com/new)
2. Send your code there, with your own name in the address:

<!-- no-test -->
```bash
git remote add origin https://github.com/YOUR-NAME/devops-path.git
git push -u origin main
```

3. Open the **Actions** tab and watch your check run
4. Now try to get a bug past it:

<!-- no-test -->
```bash
git switch -c sneaky-bug
sed -i.bak 's/"ok\\n"/"okay\\n"/' app.py && rm app.py.bak
git commit -am "feat: friendlier health page"
git push -u origin sneaky-bug
```

5. Open a pull request. A red cross appears, with a link to the test that failed
6. Make it a rule: **Settings → Rules → Rulesets**, a new branch ruleset for `main`, and turn on **Require status checks to pass**. Now nobody can merge a red pull request, not even you

Go back to the good version:

<!-- no-test -->
```bash
git switch main
```

## What you learned

- CI means every change is checked by a machine, before it is merged
- Keep the logic in scripts that run anywhere. The pipeline only starts them
- Give a pipeline as few permissions as possible

**Go deeper:** [GitHub Actions topic](../topics/github-action/README.md) · The same idea in other tools: [GitLab CI](../topics/gitlabci/README.md), [Jenkins](../topics/jenkins/README.md), [Azure DevOps](../topics/azuredevops/README.md)

**Next:** [Step 5: Kubernetes](./05-kubernetes.md)
