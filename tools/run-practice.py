#!/usr/bin/env python3
"""Run the exercises on topic practice pages, to catch pages that no longer work.

    python3 tools/run-practice.py git docker      # run these pages
    python3 tools/run-practice.py --list          # pages that can be run, as JSON
    python3 tools/run-practice.py --list --since origin/main   # only changed pages

All ```bash blocks of a page run in order in one shell, so solutions and checks
execute as a reader would type them. Put <!-- no-test --> before a block to skip
it. Pages marked "Not verified:" need an account or another OS and are not run.

The pages create containers and use local ports. Kubernetes pages change the
cluster that kubectl points at, so only use a throwaway one.
"""
import json
import pathlib
import re
import subprocess
import sys
import tempfile

ROOT = pathlib.Path(__file__).resolve().parent.parent
RUNNER_FILES = ("tools/run-practice.py", ".github/workflows/practice-tests.yml")
TIMEOUT_SECONDS = 900


def page(topic):
    return ROOT / "topics" / topic / "practice" / "README.md"


def strict(line):
    """Make a failing check stop the script.

    `set -e` ignores failures of `! command` and of the left side of `a && b`.
    """
    skipped = line.lstrip().startswith(("if ", "while ", "until ", "#"))
    continued = line.rstrip().endswith(("\\", "&&", "|"))
    if skipped or continued or not re.search(r"^\s*! | && ", line):
        return line
    return re.sub(r"(\s+#\s.*)?$", lambda m: " || exit 1" + (m.group(1) or ""), line, count=1)


def script(text):
    # No pipefail: `producer | grep -q` would fail at random with a broken pipe,
    # and a reader's shell judges a pipeline by its last command too.
    out, inside, skip, check, previous = ["set -eu"], False, False, False, ""
    for line in text.split("\n"):
        stripped = line.strip()
        if not inside and stripped == "```bash":
            inside, skip = True, "no-test" in previous
        elif inside and stripped == "```":
            inside, check = False, False
        elif inside:
            if not skip:
                out.append(strict(line) if check else line)
        elif stripped:
            previous = stripped
            if stripped.startswith("**Check"):
                check = True
            elif stripped.startswith("## "):
                check = False
    return "\n".join(out) + "\n"


def runnable():
    topics = []
    for readme in sorted(ROOT.glob("topics/*/practice/README.md")):
        text = readme.read_text()
        if "```bash" in text and "Not verified:" not in text:
            topics.append(readme.parts[-3])
    return topics


def changed_since(ref, topics):
    diff = subprocess.run(
        ["git", "diff", "--name-only", f"{ref}...HEAD"],
        cwd=ROOT, capture_output=True, text=True, check=True,
    ).stdout.split()
    if any(name in RUNNER_FILES for name in diff):
        return topics
    return [t for t in topics if f"topics/{t}/practice/README.md" in diff]


def run(topic):
    with tempfile.TemporaryDirectory() as work:
        path = pathlib.Path(work, "page.sh")
        path.write_text(script(page(topic).read_text()))
        log = pathlib.Path(work, "log")
        with log.open("wb") as handle:
            try:
                code = subprocess.run(
                    ["bash", str(path)], cwd=work, stdin=subprocess.DEVNULL,
                    stdout=handle, stderr=subprocess.STDOUT, timeout=TIMEOUT_SECONDS,
                ).returncode
            except subprocess.TimeoutExpired:
                code = "timeout"
        output = log.read_bytes().decode(errors="replace")
    if code == 0:
        print(f"PASS {topic}", flush=True)
        return True
    print(f"FAIL {topic} (exit {code})", *output.splitlines()[-60:], sep="\n", flush=True)
    return False


def main(args):
    if args[:1] == ["--list"]:
        topics = runnable()
        if args[1:2] == ["--since"]:
            topics = changed_since(args[2], topics)
        print(json.dumps([
            {"topic": t, "cluster": "throwaway cluster" in page(t).read_text()} for t in topics
        ]))
        return 0
    if not args:
        print(__doc__)
        return 2
    results = [run(topic) for topic in args]
    return 0 if all(results) else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
