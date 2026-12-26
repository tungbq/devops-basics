# Coding practice

Five small programs of the kind DevOps engineers write every week. Each comes with a test, so solve it yourself before opening the solution.

**You need:** Python 3.10 or newer.

```bash
mkdir -p /tmp/coding-practice && cd /tmp/coding-practice
```

## Exercise 1: Summarise a log (beginner)

`top_errors(lines)` returns how many `ERROR` lines each service has. A line looks like `ERROR api timeout`.

<details markdown="1">
<summary>Solution</summary>

```bash
cat > logs.py <<'PY'
from collections import Counter

def top_errors(lines):
    return Counter(line.split()[1] for line in lines if line.startswith("ERROR "))
PY
```

</details>

**Check:**

```bash
python3 -c '
from logs import top_errors
got = top_errors(["ERROR api timeout", "INFO api ok", "ERROR web boom", "ERROR api again", ""])
assert got == {"api": 2, "web": 1}, got
'
```

## Exercise 2: Sort versions (beginner)

`latest(versions)` returns the newest of versions such as `1.9.0` and `1.10.0`.

<details markdown="1">
<summary>Solution</summary>

Compare numbers, not text.

```bash
cat > versions.py <<'PY'
def latest(versions):
    return max(versions, key=lambda v: tuple(int(part) for part in v.split(".")))
PY
```

</details>

**Check:**

```bash
python3 -c '
from versions import latest
assert latest(["1.9.0", "1.10.0", "1.2.5"]) == "1.10.0"
'
```

## Exercise 3: Retry with backoff (intermediate)

`retry(action, attempts, sleep)` retries a failing call, waiting 1, 2, 4 seconds and so on, then gives up with the last error.

<details markdown="1">
<summary>Solution</summary>

Passing `sleep` in lets the test run instantly.

```bash
cat > retry.py <<'PY'
import time

def retry(action, attempts=4, sleep=time.sleep):
    for attempt in range(attempts):
        try:
            return action()
        except Exception:
            if attempt == attempts - 1:
                raise
            sleep(2 ** attempt)
PY
```

</details>

**Check:**

```bash
python3 -c '
from retry import retry
calls, waits = [], []
def flaky():
    calls.append(1)
    if len(calls) < 3: raise OSError("not yet")
    return "ok"
assert retry(flaky, sleep=waits.append) == "ok" and waits == [1, 2], waits
def broken(): raise OSError("down")
try: retry(broken, attempts=2, sleep=waits.append)
except OSError: pass
else: raise AssertionError("should have raised")
'
```

## Exercise 4: Idempotent configuration (intermediate)

`ensure_line(path, key, value)` makes a file contain `key=value` exactly once, and returns whether it changed anything.

<details markdown="1">
<summary>Solution</summary>

```bash
cat > config.py <<'PY'
from pathlib import Path

def ensure_line(path, key, value):
    file = Path(path)
    old = file.read_text() if file.exists() else ""
    kept = [line for line in old.splitlines() if not line.startswith(f"{key}=")]
    new = "\n".join([*kept, f"{key}={value}"]) + "\n"
    if new == old:
        return False
    file.write_text(new)
    return True
PY
```

</details>

**Check:** running it twice changes nothing the second time.

```bash
python3 -c '
from config import ensure_line
open("app.env", "w").write("port=80\n")
assert ensure_line("app.env", "port", "8080") is True
assert ensure_line("app.env", "port", "8080") is False
assert open("app.env").read() == "port=8080\n"
'
```

## Exercise 5: Check many hosts at once (advanced)

`check_all(hosts, probe)` probes all hosts in parallel and returns the unhealthy ones, sorted. A probe that raises counts as unhealthy.

<details markdown="1">
<summary>Solution</summary>

```bash
cat > health.py <<'PY'
from concurrent.futures import ThreadPoolExecutor

def check_all(hosts, probe):
    def healthy(host):
        try:
            return probe(host)
        except Exception:
            return False

    with ThreadPoolExecutor(max_workers=20) as pool:
        return sorted(host for host, ok in zip(hosts, pool.map(healthy, hosts)) if not ok)
PY
```

</details>

**Check:** ten slow probes finish together.

```bash
python3 -c '
import time
from health import check_all
def probe(host):
    time.sleep(0.5)
    if host == "h3": raise OSError("refused")
    return host != "h7"
start = time.time()
assert check_all([f"h{i}" for i in range(10)], probe) == ["h3", "h7"]
assert time.time() - start < 3
'
```

## Clean up

```bash
cd /tmp && rm -rf /tmp/coding-practice
```

## Go further

- More exercises: [practice.md](../practice.md)
