# Ansible playbook reports changed on every run

A playbook sets up the shop server, and it runs every hour. Nothing on the server changes, yet every run reports changes and restarts the shop. The configuration file gets longer each time.

**Level:** beginner. **You need:** Docker.

## Start

```bash
./labs/lab.sh start ansible-changes-on-every-run
```

```text
$ docker exec lab-ansible-changes-on-every-run-server-1 ansible-playbook playbook.yml
localhost : ok=4  changed=4  unreachable=0  failed=0

$ docker exec lab-ansible-changes-on-every-run-server-1 cat /etc/shop.conf
max_connections=200
timezone=UTC
max_connections=200
timezone=UTC
max_connections=200
timezone=UTC
```

## Your task

Change `labs/.work/ansible-changes-on-every-run/playbook.yml` so that:

- a second run reports `changed=0` and does not restart the shop
- `/etc/shop.conf` has each setting exactly once
- a new server is still set up correctly

When you think it is fixed, go back to the main folder of the repository and run:

```bash
./labs/lab.sh check ansible-changes-on-every-run
```

## Hints

<details markdown="1">
<summary>Hint 1</summary>

Which modules does the playbook use? Can `command` and `shell` know whether anything changed?

</details>

<details markdown="1">
<summary>Hint 2</summary>

Ansible has modules that describe a result instead of a command: `file` for a folder, `copy` or `template` for a whole file, `lineinfile` for one line in a file you share with others.

</details>

<details markdown="1">
<summary>Hint 3</summary>

`lineinfile` does not remove lines that are there twice. If the playbook owns the file, write the whole file.

</details>

## Solution

<details markdown="1">
<summary>Show the cause and the fix</summary>

### Cause

`command` and `shell` just run what you give them. Ansible cannot know whether that changed anything, so it reports `changed` each time, and `changed` triggers the restart. `echo ... >>` really does change the file, by adding the same line again.

### Fix

Describe the result you want:

```yaml
- name: Create the data folder
  ansible.builtin.file:
    path: /srv/shop
    state: directory
    mode: "0755"

- name: Write the configuration
  ansible.builtin.copy:
    dest: /etc/shop.conf
    mode: "0644"
    content: |
      max_connections=200
      timezone=UTC
  notify: Restart the shop
```

To let the lab apply this fix for you: `./labs/lab.sh solve ansible-changes-on-every-run`

### How to avoid it

- Run the playbook twice in your tests, and fail when the second run reports a change. Molecule has this check built in
- If you must use `command`, add `creates` or `changed_when`, so Ansible knows when it did something
- `ansible-lint` warns about `command` and `shell` tasks that report a change each time

</details>

## Clean up

```bash
./labs/lab.sh stop ansible-changes-on-every-run
```

Read more: [Ansible: desired state](https://docs.ansible.com/ansible/latest/getting_started/get_started_playbook.html) · [Ansible topic](../../topics/ansible/README.md)
