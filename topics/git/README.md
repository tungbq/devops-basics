# Git

Git remembers every version of your files, who changed them, and why. It lets many people work on the same code without overwriting each other.

<!-- tested -->

## In short

Each **commit** is a snapshot of the whole project with a message. A **branch** is a name that points to a commit and moves forward with your work. That is why creating a branch costs nothing.

Every copy of a repository contains the full history. You can work, compare and go back without a network, and share your commits later.

```mermaid
flowchart LR
  W[Your files] -- git add --> S[Staging area] -- git commit --> L[Local history] -- git push --> R[(GitHub, GitLab)]
  R -- git fetch --> L
  L -- git switch or merge --> W
```

| Word | Meaning |
| :-- | :-- |
| **Staging area** | What goes into the next commit. You choose, change by change |
| **HEAD** | The commit you are working on now |
| **Remote** | A copy somewhere else. It is usually called `origin` |
| **Merge** | Bring two lines of work together |
| **Pull request** | Ask others to look at your branch before it is merged. This comes from GitHub, not from Git |

## Try it

You need [Git](https://git-scm.com/downloads). Create a repository and two versions:

```bash
rm -rf /tmp/git-lesson && mkdir /tmp/git-lesson && cd /tmp/git-lesson
git init -b main
git config user.name "Your Name"
git config user.email "you@example.com"

echo "timeout: 30" > settings.yaml
git add settings.yaml
git commit -m "feat: add settings"
echo "timeout: 3" > settings.yaml
git commit -am "fix: shorter timeout"
```

Something is slow since yesterday. Who changed what, and why?

```bash
git log --oneline -- settings.yaml
git diff HEAD~1 -- settings.yaml
git blame settings.yaml
```

```text
-timeout: 30
+timeout: 3
```

Take that one change back, and keep the history:

```bash
git revert --no-edit HEAD
cat settings.yaml | grep 'timeout: 30'
git log --oneline
```

## Commands for every day

```sh
git status                      # where am I, what changed?
git switch -c my-change         # start a new branch
git add -p                      # choose piece by piece what goes in
git diff --staged               # look before you commit
git pull --rebase               # get the work of others, put yours on top
git stash                       # put unfinished work aside, bring it back with: git stash pop
git log --oneline --graph --all # the whole picture
git reflog                      # everything HEAD did. This finds "lost" commits
```

## How do I undo that?

| Situation | Command |
| :-- | :-- |
| Throw away changes in a file, not committed yet | `git restore FILE` (they are really gone) |
| Take a file out of the next commit | `git restore --staged FILE` |
| Repair the last commit, not pushed yet | `git commit --amend` |
| Undo a commit that others already have | `git revert COMMIT` |
| Bring back a deleted branch | `git reflog`, then `git switch -c NAME COMMIT` |

## Mistakes that hurt

| Mistake | What happens | Better |
| :-- | :-- | :-- |
| A password in a commit | It stays in the history, also after you delete the line | Change the password first, then clean up. Use a `.gitignore` |
| `git push --force` on a shared branch | The work of others disappears | `git revert`, or `--force-with-lease` on your own branch |
| One big commit on Friday | Nobody can review it, and nobody can undo half of it | Small commits, each with one reason |
| A branch that lives for weeks | A merge with a hundred conflicts | Merge small pieces often |
| Message: "fix" | In a year nobody knows why | Say why: "fix: longer timeout, the bank answers slowly" |

## Learn more

- **Do it with a real app:** [step 1 of the learning path](../../getting-started/01-git.md)
- **Exercises with solutions:** [conflicts, a deleted branch, find the commit that broke it](./practice/README.md)
- **Useful settings and shortcuts:** [tips](./TIPS.md)
- **Official:** [the free book Pro Git](https://git-scm.com/book), [cheat sheet](https://git-scm.com/cheat-sheet), [GitHub's Git guides](https://github.com/git-guides)
- **Play:** [Learn Git Branching](https://learngitbranching.js.org/), a game in your browser
