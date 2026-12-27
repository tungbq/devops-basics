# GitHub Actions basics

Write a first workflow that runs on every push, and see where to read its result.

## Github Action - Helloworld

- Create new workflow

```
name: GitHub Actions Helloworld
on: [push]
jobs:
  Welcome-GitHub-Actions:
    runs-on: ubuntu-latest
    steps:
      - run: echo " Hello world! 🎉 The job was automatically triggered by a ${{ Github.event_name }} event."
```
