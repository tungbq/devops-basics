# No space left on device, but du finds no large files

The disk of the orders server was full. A colleague found a huge log file and deleted it. The disk is still full, and now nobody can find what uses the space.

**Level:** intermediate. **You need:** Docker.

## Start

```bash
./labs/lab.sh start linux-disk-full-deleted-file
```

Log in to the server and look:

```bash
docker exec -it lab-linux-disk-full-deleted-file-server-1 sh
```

```text
# df -h /var/log/shop
Filesystem                Size      Used Available Use% Mounted on
tmpfs                    48.0M     48.0M         0 100% /var/log/shop

# du -sh /var/log/shop
0       /var/log/shop
```

## Your task

Free the space **without restarting the container**. When you are done, the orders service must be running and writing to `/var/log/shop/orders.log` again.

When you think it is fixed, go back to the main folder of the repository and run:

```bash
./labs/lab.sh check linux-disk-full-deleted-file
```

## Hints

<details markdown="1">
<summary>Hint 1</summary>

`du` counts the files it can see by name. `df` counts used blocks. When they disagree, some file has no name any more but still exists. When does Linux really delete a file?

</details>

<details markdown="1">
<summary>Hint 2</summary>

Find processes that still hold a deleted file open:

```bash
ls -l /proc/[0-9]*/fd 2>/dev/null | grep deleted
```

To see which process it is, look for the same file in `/proc/<number>/fd`, or use `ps`.

</details>

## Solution

<details markdown="1">
<summary>Show the cause and the fix</summary>

### Cause

Deleting a file removes its name. The data stays until the last process that has the file open closes it. The orders service opened its log once and never closed it, so it keeps the full 48 MB, and it goes on writing to a file nobody can see.

### Fix

Restart the service, so it closes the old file and opens a new one. Here a small supervisor starts it again, like systemd would:

```bash
pkill -f '^sh /app/orders.sh'
```

On a real server: `systemctl restart orders`. If you cannot restart, empty the file through the process instead, with its process and file numbers: `: > /proc/<pid>/fd/<fd>`. That frees the space, but the new log lines stay hidden until the next restart.

To let the lab apply this fix for you: `./labs/lab.sh solve linux-disk-full-deleted-file`

### How to avoid it

- To empty a log that is in use, run `truncate -s 0 orders.log` instead of deleting it
- Let `logrotate` do it. Use `postrotate` to tell the service to reopen its log, or `copytruncate` if it cannot
- Get a warning at 80% disk use, not at 100%

</details>

## Clean up

```bash
./labs/lab.sh stop linux-disk-full-deleted-file
```

Read more: [proc file descriptors](https://man7.org/linux/man-pages/man5/proc_pid_fd.5.html) · [Shell topic](../../topics/shell/README.md)
