#!/bin/sh
# Runs Terraform from its official image in this folder.
folder=$(cd "$(dirname "$0")" && pwd)
# "apply" asks a question, which only works in a terminal
if [ -t 0 ] && [ -t 1 ]; then terminal=-it; else terminal=-i; fi
exec docker run --rm "$terminal" --user "$(id -u):$(id -g)" -e HOME=/tmp \
  -v "$folder:/work" -w /work hashicorp/terraform:1.14 "$@"
