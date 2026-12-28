#!/usr/bin/env bash
# MkDocs reads only docs/, so link the content folders of this repo into it.
set -euo pipefail

cd "$(dirname "$0")/../docs"
for name in topics getting-started projects troubleshooting assets CONTRIBUTING.md ROADMAP.md; do
  ln -sfn "../$name" "$name"
done
