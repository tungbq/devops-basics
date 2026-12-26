# Python practice for DevOps

Five scripts that mirror everyday automation: parsing, checking, calling processes and testing.

**You need:** Python 3.9 or newer. Only the standard library is used.

```bash
mkdir -p /tmp/python-practice && cd /tmp/python-practice
```

## Exercise 1: Read a JSON inventory (beginner)

Print the names of the servers whose `env` is `prod`, one per line.

```bash
cat > servers.json <<'JSON'
[{"name": "web-1", "env": "prod"}, {"name": "web-2", "env": "dev"}, {"name": "db-1", "env": "prod"}]
JSON
```

<details markdown="1">
<summary>Solution</summary>

```bash
cat > prod.py <<'PY'
import json

with open("servers.json") as f:
    for server in json.load(f):
        if server["env"] == "prod":
            print(server["name"])
PY
python3 prod.py > prod.txt
```

</details>

**Check:**

```bash
test "$(tr '\n' ' ' < prod.txt)" = "web-1 db-1 "
```

## Exercise 2: A command line tool with exit codes (beginner)

Write `disk.py --max PERCENT` that exits with code 1 when the root disk is fuller than the limit.

<details markdown="1">
<summary>Solution</summary>

```bash
cat > disk.py <<'PY'
import argparse
import shutil
import sys

parser = argparse.ArgumentParser()
parser.add_argument("--max", type=float, default=80)
args = parser.parse_args()

usage = shutil.disk_usage("/")
percent = usage.used / usage.total * 100
print(f"root disk {percent:.1f}% used")
sys.exit(1 if percent > args.max else 0)
PY
```

</details>

**Check:**

```bash
python3 disk.py --max 100
! python3 disk.py --max -1
```

## Exercise 3: Run a command and handle failure (intermediate)

Write a function that runs a command with a timeout and returns its output, or a clear error.

<details markdown="1">
<summary>Solution</summary>

```bash
cat > run.py <<'PY'
import subprocess
import sys

def run(cmd, timeout=10):
    try:
        done = subprocess.run(cmd, capture_output=True, text=True, timeout=timeout, check=True)
    except subprocess.TimeoutExpired:
        return f"error: timed out after {timeout}s"
    except subprocess.CalledProcessError as err:
        return f"error: exit code {err.returncode}"
    return done.stdout.strip()

print(run([sys.executable, "-c", "print('ok')"]))
print(run([sys.executable, "-c", "raise SystemExit(4)"]))
print(run([sys.executable, "-c", "import time; time.sleep(5)"], timeout=1))
PY
python3 run.py > run.txt
```

</details>

**Check:**

```bash
grep -qx ok run.txt
grep -qx "error: exit code 4" run.txt
grep -qx "error: timed out after 1s" run.txt
```

## Exercise 4: HTTP health check (intermediate)

Start a local web server, then write a script that reports `UP` or `DOWN` for a URL.

<details markdown="1">
<summary>Solution</summary>

```bash
python3 -m http.server 18765 --bind 127.0.0.1 >/dev/null 2>&1 &
server=$!
sleep 1
cat > health.py <<'PY'
import sys
import urllib.request

try:
    with urllib.request.urlopen(sys.argv[1], timeout=3) as response:
        print("UP", response.status)
except OSError:
    print("DOWN")
PY
python3 health.py http://127.0.0.1:18765/ > up.txt
kill "$server"; wait "$server" 2>/dev/null || true
python3 health.py http://127.0.0.1:18765/ > down.txt
```

</details>

**Check:**

```bash
grep -qx "UP 200" up.txt
grep -qx DOWN down.txt
```

## Exercise 5: Test your code (advanced)

Write a function that turns `"90s"`, `"5m"` and `"2h"` into seconds, rejects anything else, and cover it with `unittest`.

<details markdown="1">
<summary>Solution</summary>

```bash
cat > duration.py <<'PY'
import re

UNITS = {"s": 1, "m": 60, "h": 3600}

def seconds(text):
    match = re.fullmatch(r"(\d+)([smh])", text)
    if not match:
        raise ValueError(f"bad duration: {text!r}")
    return int(match[1]) * UNITS[match[2]]
PY
cat > test_duration.py <<'PY'
import unittest

from duration import seconds

class SecondsTest(unittest.TestCase):
    def test_units(self):
        self.assertEqual([seconds("90s"), seconds("5m"), seconds("2h")], [90, 300, 7200])

    def test_rejects_garbage(self):
        for bad in ["", "5", "m5", "1d"]:
            with self.assertRaises(ValueError):
                seconds(bad)
PY
```

</details>

**Check:**

```bash
python3 -m unittest -q test_duration
```

## Clean up

```bash
cd /tmp && rm -rf /tmp/python-practice
```

## Go further

- Examples in this repo: [advanced/examples](../advanced/examples/)
