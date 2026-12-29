# Step 1: Keep every version of your app with Git

Every change you make can break something. Git remembers each version, so you can always see what changed, and go back.

## Create the app

It is a web app of one file. It says hello, says whether it is healthy, and counts its visits.

```bash
mkdir -p ~/devops-path && cd ~/devops-path
cat > app.py <<'PY'
import os
import signal
import sys
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

VERSION = os.environ.get("VERSION", "dev")
visits = 0


def answer(path):
    global visits
    if path == "/":
        visits += 1
        return 200, f"Hello from version {VERSION}\n"
    if path == "/health":
        return 200, "ok\n"
    if path == "/metrics":
        return 200, f"# TYPE visits_total counter\nvisits_total {visits}\n"
    return 404, "Not found\n"


class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        code, text = answer(self.path)
        self.send_response(code)
        self.send_header("Content-Type", "text/plain")
        self.end_headers()
        self.wfile.write(text.encode())


if __name__ == "__main__":
    signal.signal(signal.SIGTERM, lambda *_: sys.exit(0))  # stop at once when asked to
    ThreadingHTTPServer(("", 8080), Handler).serve_forever()
PY
```

Start it in the background, visit it, and stop it:

```bash
python3 app.py 2>/dev/null &
sleep 1
curl http://localhost:8080
kill $!
```

```text
Hello from version dev
```

## Write a test

A test is a small program that uses your app and complains when the answer is wrong.

```bash
cat > test_app.py <<'PY'
import unittest

from app import answer


class AppTest(unittest.TestCase):
    def test_says_hello(self):
        self.assertEqual(answer("/"), (200, "Hello from version dev\n"))

    def test_is_healthy(self):
        self.assertEqual(answer("/health"), (200, "ok\n"))

    def test_unknown_page(self):
        self.assertEqual(answer("/nothing-here")[0], 404)


if __name__ == "__main__":
    unittest.main()
PY
python3 -m unittest
```

It ends with `OK`.

## Save the first version

```bash
git init -b main
git config user.name "Your Name"
git config user.email "you@example.com"
echo "__pycache__/" > .gitignore
git add .
git commit -m "feat: add the hello app"
```

`git add` chooses what goes into the next version. `git commit` saves it with a message that tells others why.

## Make a mistake, and undo it

Work on a **branch**, a separate line of versions, so that `main` always works.

```bash
git switch -c friendlier-hello
sed -i.bak 's/Hello from/Good morning from/' app.py && rm app.py.bak
git diff
git commit -am "feat: say good morning"
```

`git diff` shows the line that changed. Now run the test again. It fails, because the test still expects "Hello":

```bash
python3 -m unittest || echo "The test found it"
```

It is also a bad idea in the evening. Take the change back:

```bash
git revert --no-edit HEAD
git log --oneline
```

`git revert` adds a new version that undoes the old one. Nothing is lost, and everybody can see what happened.

**Check:** the test passes again, and there are three versions.

```bash
python3 -m unittest 2>&1 | tail -1 | grep -qx OK
test "$(git rev-list --count HEAD)" = 3
git switch main
```

## What you learned

- A commit is a saved version with a reason. Make small ones
- `main` stays in a working state. Changes start on a branch
- A test tells you about a mistake before a user does

**Go deeper:** [Git topic](../topics/git/README.md) · [Git exercises](../topics/git/practice/README.md), such as finding the commit that broke something

**Next:** [Step 2: Docker](./02-docker.md)
