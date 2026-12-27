# Git tips

## Stop tracking a file that is now in .gitignore

`.gitignore` only affects files Git does not track yet. Remove the file from the index and keep it on disk:

```bash
git rm --cached path/to/file
git commit -m "Stop tracking path/to/file"
```

For a folder, add `-r`. The file stays in the history, so change any password it contained.

Source: https://stackoverflow.com/questions/1274057/how-do-i-make-git-forget-about-a-file-that-was-tracked-but-is-now-in-gitignore
