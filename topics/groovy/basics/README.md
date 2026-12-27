# Groovy basics

Install Groovy and run small scripts that show the parts Jenkins pipelines use.

## Install Groovy

- See: [groovy guide](../../groovy/README.md)

## Run the examples

| Script | What it shows |
|---|---|
| [basic-concept.groovy](./basic-concept.groovy) | Variables, conditions, loops, functions |
| [collections-and-closures.groovy](./collections-and-closures.groovy) | Closures, lists, maps, safe navigation |
| [json-and-files.groovy](./json-and-files.groovy) | Read and write files and JSON |

```bash
cd topics/groovy/basics
groovy basic-concept.groovy
```

No Groovy installed? Use a container:

```bash
docker run --rm -v "$PWD":/scripts -w /scripts groovy:4.0-jdk17 groovy collections-and-closures.groovy
```
