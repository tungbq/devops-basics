## 1. What is Python?

### Overview

- Python's combination of simplicity, power, extensive libraries, community support, and adaptability to various DevOps tasks makes it a go-to language for many professionals in this field.
- Its effectiveness in automating workflows, managing infrastructure, and integrating with a plethora of tools solidifies its role as a key player in the DevOps landscape.

### Python workflow

1. Create a virtual environment: `python3 -m venv .venv && source .venv/bin/activate`.
2. Install the packages you need and list them in `requirements.txt`.
3. Write the script with command line arguments and meaningful exit codes.
4. Lint it and test it, for example with `ruff` and `pytest`.
5. Run it from CI or on a schedule.

### How it fits together

How Python glues DevOps tools together.

```mermaid
flowchart LR
  S[Script] --> L[Standard library]
  S --> V[venv + pip packages]
  S --> C[Run CLI tools]
  S --> A[Call APIs and cloud SDKs]
  S --> T[Tests in CI]
```

### Official website documentation of Python

- https://www.python.org/doc/

## 2. Prerequisites

- Basic command line
- No programming experience is needed to start

## 3. Installation

### How to install Python?

- Visit the Python Downloads Page to access the latest version of Python suitable for your operating system.
- https://www.python.org/downloads/

## 4. Basics of Python

### Python getting started

- If you're new to Python, the Python Official Getting Started Guide provides comprehensive insights into setting up and beginning your Python journey.
- https://www.python.org/about/gettingstarted/

### Python Hello World

- Explore the [helloworld.py](./basics/helloworld.py) file in the helloworld directory to get a basic introduction to running a Python script.
- Run `cd helloworld; python3 helloworld.py`

## 5. Beyond the Basics

### Hands-On Example

- Find more examples at [advanced](https://github.com/tungbq/devops-basics/tree/main/topics/python/advanced)

## 6. More...

### Python cheatsheet

- https://www.pythoncheatsheet.org/

### Recommended Books

- _Automate the Boring Stuff with Python_ by Al Sweigart (No Starch Press). Free to read: https://automatetheboringstuff.com/
- _Python Crash Course_ by Eric Matthes (No Starch Press).
