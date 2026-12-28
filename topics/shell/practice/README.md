# Shell scripting practice

Five small tasks you will actually meet on a server: reading logs, writing safe scripts, and cleaning up files.

**You need:** `bash` and standard Linux tools.

```bash
mkdir -p /tmp/shell-practice && cd /tmp/shell-practice
cat > access.log <<'LOG'
10.0.0.1 GET /home 200
10.0.0.2 GET /login 500
10.0.0.1 GET /home 200
10.0.0.3 POST /login 200
10.0.0.1 GET /admin 403
10.0.0.2 GET /home 500
LOG
```

## Exercise 1: Who is the busiest client? (beginner)

Print the IP address with the most requests and save it to `top-ip.txt`.

<details markdown="1">
<summary>Solution</summary>

```bash
awk '{print $1}' access.log | sort | uniq -c | sort -rn | awk 'NR==1 {print $2}' > top-ip.txt
```

</details>

**Check:**

```bash
grep -qx 10.0.0.1 top-ip.txt
```

## Exercise 2: A script that fails loudly (beginner)

Write `backup.sh SRC DEST` that archives a folder. It must stop on any error and print usage when arguments are missing.

<details markdown="1">
<summary>Solution</summary>

```bash
cat > backup.sh <<'SH'
#!/usr/bin/env bash
set -euo pipefail
if [ $# -ne 2 ]; then
  echo "usage: $0 SRC DEST" >&2
  exit 2
fi
mkdir -p "$2"
tar -czf "$2/backup-$(date +%Y%m%d-%H%M%S).tar.gz" -C "$1" .
SH
chmod +x backup.sh
mkdir -p data && echo hello > data/file.txt
./backup.sh data backups
```

</details>

**Check:** the archive holds the file, and a call with no arguments exits with code 2.

```bash
tar -tzf backups/backup-*.tar.gz | grep -q file.txt
rc=0; ./backup.sh 2>/dev/null || rc=$?; test "$rc" -eq 2
```

## Exercise 3: Always clean up temporary files (intermediate)

Write a script that creates a temporary file and removes it even when the script fails.

<details markdown="1">
<summary>Solution</summary>

```bash
cat > safe.sh <<'SH'
#!/usr/bin/env bash
set -euo pipefail
tmp=$(mktemp)
trap 'rm -f "$tmp"' EXIT
echo "$tmp" > tmp-path.txt
false   # simulate a failure
SH
bash safe.sh || true
```

</details>

**Check:**

```bash
test ! -e "$(cat tmp-path.txt)"
```

## Exercise 4: Retry with backoff (intermediate)

Write a function `retry` that runs a command up to 5 times, waiting a little longer each time.

<details markdown="1">
<summary>Solution</summary>

```bash
retry() {
  local attempt
  for attempt in 1 2 3 4 5; do
    "$@" && return 0
    echo "attempt $attempt failed" >&2
    sleep "0.$attempt"
  done
  return 1
}
echo 0 > count
flaky() { local n=$(( $(cat count) + 1 )); echo "$n" > count; [ "$n" -ge 3 ]; }
retry flaky
```

</details>

**Check:** it succeeded on the third try.

```bash
grep -qx 3 count
```

## Exercise 5: Error rate report (advanced)

For every path in `access.log`, print `path total errors`, where an error is a status of 500 or above. Sort by errors, highest first.

<details markdown="1">
<summary>Solution</summary>

```bash
awk '{ total[$3]++; if ($4 >= 500) err[$3]++ }
     END { for (p in total) print p, total[p], err[p]+0 }' access.log | sort -k3,3nr -k1,1 > report.txt
cat report.txt
```

</details>

**Check:**

```bash
test "$(wc -l < report.txt)" -eq 3
grep -qx "/home 3 1" report.txt
grep -qx "/login 2 1" report.txt
```

## Clean up

```bash
cd /tmp && rm -rf /tmp/shell-practice
```

## Go further

- More exercises with answers: [advanced/excercise](../advanced/excercise/)
- [Shell scripting tutorial](https://github.com/techarkit/shell-scripting-tutorial?tab=readme-ov-file)

## Next: repair something broken

Try the break-and-fix labs: [a full disk without large files](../../../labs/linux-disk-full-deleted-file/README.md).
