## 1. What is Shell?

### Overview

- A shell script is a computer program designed to be run by a Unix shell, a command-line interpreter. The various dialects of shell scripts are considered to be scripting languages.
- Typical operations performed by shell scripts include file manipulation, program execution, and printing text. A script which sets up the environment, runs the program, and does any necessary cleanup or logging, is called a wrapper.

### Shell workflow

1. Start the script with `#!/usr/bin/env bash` and `set -euo pipefail`.
2. Make it executable and run it: `chmod +x script.sh && ./script.sh`.
3. Check it with `shellcheck script.sh`, and trace it with `bash -x` when it misbehaves.
4. Run it from cron or CI, and act on its exit code.

### How it fits together

A shell reads a command line, expands it, and connects programs with pipes.

```mermaid
flowchart LR
  I[Command line] --> E[Expand variables and globs] --> C1[command 1]
  C1 -- stdout pipe --> C2[command 2] --> F[(File)]
  C1 -- stderr --> T[Terminal or log]
  C2 --> X[Exit code]
```

### Official website documentation of Shell

- https://en.wikipedia.org/wiki/Shell_script

## 2. Prerequisites

- K8s, docker, linux

## 3. Installation

### How to install Shell?

- Just install Linux then you would have shell enviroment as well

## 4. Basics of Shell

### Shell getting started

- https://www.shellscript.sh/

### Shell Hello World

- See: [basics](https://github.com/tungbq/devops-basics/tree/main/topics/shell/basics)

## 5. Beyond the Basics

### Hands-On Example

- Do more practice execises at [advanced](https://github.com/tungbq/devops-basics/tree/main/topics/shell/advanced)

## 6. More...

### Shell cheatsheet

```bash
set -euo pipefail                   # stop on errors, unset variables and failed pipes
name="${1:-world}"                  # first argument, with a default
today=$(date +%F)                   # command output into a variable
for i in 1 2; do echo "$i"; done    # loop
echo $?                             # exit code of the last command

bash -n script.sh                   # syntax check only
bash -x script.sh                   # trace each command
shellcheck script.sh                # find common mistakes
```

More: https://cmd.tungbq.dev/#bash-scripting

### Recommended Books

- _The Linux Command Line_ by William Shotts (No Starch Press). Free to read: https://linuxcommand.org/tlcl.php
- _Learning the bash Shell_ by Cameron Newham and Bill Rosenblatt (O'Reilly).
