# Git practice

Five exercises, from first commit to recovering lost work. Run them in order in one terminal.

**You need:** `git` 2.28 or newer. Everything happens in a throwaway folder.

```bash
mkdir -p /tmp/git-practice && cd /tmp/git-practice
git init -b main app && cd app
git config user.name "Practice" && git config user.email "practice@example.com"
```

## Exercise 1: Commit only what you mean to (beginner)

Create `app.py` and `secrets.env`. Commit `app.py`, and make Git ignore the secrets file for good.

<details markdown="1">
<summary>Solution</summary>

```bash
echo 'print("hello")' > app.py
echo 'API_KEY=not-a-real-key' > secrets.env
echo '*.env' > .gitignore
git add app.py .gitignore
git commit -m "feat: add app"
```

</details>

**Check:** the secrets file is ignored and not tracked.

```bash
git check-ignore -q secrets.env
test -z "$(git ls-files secrets.env)"
```

## Exercise 2: Resolve a merge conflict (beginner)

Change the greeting on a branch called `feature`, change the same line on `main`, then merge and keep both words.

<details markdown="1">
<summary>Solution</summary>

```bash
git switch -c feature
echo 'print("hello team")' > app.py
git commit -am "feat: greet the team"
git switch main
echo 'print("hello world")' > app.py
git commit -am "feat: greet the world"
git merge feature || true            # stops with a conflict
echo 'print("hello world and team")' > app.py
git add app.py
git commit --no-edit
```

</details>

**Check:** the merge commit has two parents and no conflict markers remain.

```bash
git rev-parse -q --verify HEAD^2 >/dev/null
! grep -q '^<<<<<<<' app.py
```

## Exercise 3: Undo a pushed commit safely (intermediate)

A bad commit is already shared, so you must not rewrite history. Undo it.

<details markdown="1">
<summary>Solution</summary>

```bash
echo 'raise SystemExit("broken")' >> app.py
git commit -am "feat: this breaks the app"
git revert --no-edit HEAD
```

</details>

**Check:** the file is fixed and both commits are still in the log.

```bash
! grep -q broken app.py
git log --oneline | grep -q 'Revert'
```

## Exercise 4: Recover a deleted branch (intermediate)

Commit on a new branch, delete the branch, then get the commit back.

<details markdown="1">
<summary>Solution</summary>

```bash
git switch -c experiment
echo "important idea" > idea.txt
git add idea.txt && git commit -m "docs: capture idea"
git switch main
git branch -D experiment
git reflog                                   # every place HEAD has been
lost=$(git log -g -1 --format=%h --grep-reflog='commit: docs: capture idea')
git branch rescued "$lost"
```

</details>

**Check:**

```bash
git show rescued:idea.txt | grep -q "important idea"
```

## Exercise 5: Find the commit that broke it (advanced)

Make ten commits where number 7 introduces a bug, then let `git bisect` find it without reading the history yourself.

<details markdown="1">
<summary>Solution</summary>

```bash
for i in $(seq 1 10); do
  echo "change $i" >> changes.log
  if [ "$i" -eq 7 ]; then echo "BUG" > status.txt; fi
  if [ "$i" -eq 1 ]; then echo "OK" > status.txt; fi
  git add . && git commit -qm "change $i"
done
git bisect start HEAD HEAD~9
git bisect run grep -q OK status.txt
git log -1 --format=%s refs/bisect/bad > /tmp/git-practice/culprit.txt
git bisect reset
```

</details>

**Check:**

```bash
grep -qx "change 7" /tmp/git-practice/culprit.txt
```

## Clean up

```bash
cd /tmp && rm -rf /tmp/git-practice
```

## Go further

- [Gitflow workflow](https://www.atlassian.com/git/tutorials/comparing-workflows/gitflow-workflow)
