#!/usr/bin/env python3
"""Run the exercises and lessons, to catch pages that no longer work.

    python3 tools/run-practice.py git docker      # run these topics
    python3 tools/run-practice.py path            # run the learning path, step by step
    python3 tools/run-practice.py --list          # pages that can be run, as JSON
    python3 tools/run-practice.py --list --since origin/main   # only changed pages

All ```bash blocks of a page run in order in one shell, so solutions and checks
execute as a reader would type them. Put <!-- no-test --> before a block to skip
it. Pages marked "Not verified:" need an account or another OS and are not run.
The main page of a topic is run too when it contains <!-- tested -->.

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


def pages(topic):
    """The pages to run, as groups. The pages of a group share one shell."""
    if topic == "path":
        return [sorted((ROOT / "getting-started").glob("0*.md"))]
    lesson = ROOT / "topics" / topic / "README.md"
    practice = ROOT / "topics" / topic / "practice" / "README.md"
    groups = [[lesson]] if "<!-- tested -->" in lesson.read_text() else []
    if practice.exists() and "Not verified:" not in practice.read_text():
        groups.append([practice])
    return groups


def text_of(topic):
    return "\n".join(p.read_text() for group in pages(topic) for p in group)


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
    topics = ["path"] + sorted(p.parent.name for p in ROOT.glob("topics/*/README.md"))
    return [t for t in topics if "```bash" in text_of(t)]


def changed_since(ref, topics):
    diff = subprocess.run(
        ["git", "diff", "--name-only", f"{ref}...HEAD"],
        cwd=ROOT, capture_output=True, text=True, check=True,
    ).stdout.split()
    if any(name in RUNNER_FILES for name in diff):
        return topics
    return [t for t in topics if any(str(p.relative_to(ROOT)) in diff for g in pages(t) for p in g)]


def run(topic):
    return all([run_group(topic, group) for group in pages(topic)])


def run_group(topic, group):
    name = topic if len(group) > 1 else str(group[0].relative_to(ROOT).parent)
    with tempfile.TemporaryDirectory() as work:
        path = pathlib.Path(work, "page.sh")
        path.write_text(script("\n".join(p.read_text() for p in group)))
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
        print(f"PASS {name}", flush=True)
        return True
    print(f"FAIL {name} (exit {code})", *output.splitlines()[-60:], sep="\n", flush=True)
    return False


def main(args):
    if args[:1] == ["--list"]:
        topics = runnable()
        if args[1:2] == ["--since"]:
            topics = changed_since(args[2], topics)
        print(json.dumps([
            {"topic": t, "cluster": "throwaway cluster" in text_of(t)} for t in topics
        ]))
        return 0
    if not args:
        print(__doc__)
        return 2
    results = [run(topic) for topic in args]
    return 0 if all(results) else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
