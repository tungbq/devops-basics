# Ansible practice

Write idempotent playbooks against your own machine, so you need no servers.

**You need:** `ansible-core` 2.15 or newer (`pip install ansible-core` in a virtual environment).

```bash
mkdir -p /tmp/ansible-practice && cd /tmp/ansible-practice
printf '[local]\nlocalhost ansible_connection=local\n' > inventory.ini
```

## Exercise 1: Ad hoc commands (beginner)

Check that Ansible can reach the host, then create a directory without writing a playbook.

<details markdown="1">
<summary>Solution</summary>

```bash
ansible -i inventory.ini local -m ansible.builtin.ping
ansible -i inventory.ini local -m ansible.builtin.file -a "path=$PWD/site state=directory"
```

</details>

**Check:**

```bash
test -d site
```

## Exercise 2: An idempotent playbook (beginner)

Write a playbook that creates `site/app.conf`. A second run must report no changes.

<details markdown="1">
<summary>Solution</summary>

```bash
cat > site.yml <<'YAML'
- name: Configure the app
  hosts: local
  gather_facts: false
  tasks:
    - name: Write the configuration
      ansible.builtin.copy:
        dest: "{{ playbook_dir }}/site/app.conf"
        content: "port = 8080\n"
        mode: "0644"
YAML
ansible-playbook -i inventory.ini site.yml
ansible-playbook -i inventory.ini site.yml | tee second-run.txt
```

</details>

**Check:**

```bash
grep -E 'changed=0 ' second-run.txt
```

## Exercise 3: Templates, variables and handlers (intermediate)

Generate the config from a template. Run a "restart" handler only when the file changes.

<details markdown="1">
<summary>Solution</summary>

```bash
printf 'port = {{ app_port }}\nworkers = {{ app_workers }}\n' > app.conf.j2
cat > site.yml <<'YAML'
- name: Configure the app
  hosts: local
  gather_facts: false
  vars:
    app_port: 8080
    app_workers: 2
  tasks:
    - name: Write the configuration
      ansible.builtin.template:
        src: app.conf.j2
        dest: "{{ playbook_dir }}/site/app.conf"
        mode: "0644"
      notify: Restart app
  handlers:
    - name: Restart app
      ansible.builtin.shell: echo restarted >> "{{ playbook_dir }}/restarts.log"
      changed_when: true
YAML
ansible-playbook -i inventory.ini site.yml
ansible-playbook -i inventory.ini site.yml
ansible-playbook -i inventory.ini site.yml -e app_port=9090
```

</details>

**Check:** three runs, but only two changed the file, so two restarts.

```bash
grep -x 'port = 9090' site/app.conf
test "$(wc -l < restarts.log)" -eq 2
```

## Exercise 4: Keep a secret encrypted (intermediate)

Store a password with Ansible Vault and use it in a playbook without printing it.

<details markdown="1">
<summary>Solution</summary>

```bash
echo 'practice-only-vault-password' > .vault-pass
echo 'db_password: not-a-real-password' > secret.yml
ansible-vault encrypt --vault-password-file .vault-pass secret.yml
cat > secret-play.yml <<'YAML'
- name: Use a secret
  hosts: local
  gather_facts: false
  vars_files:
    - secret.yml
  tasks:
    - name: Write the credential file
      ansible.builtin.copy:
        dest: "{{ playbook_dir }}/site/db.env"
        content: "DB_PASSWORD={{ db_password }}\n"
        mode: "0600"
      no_log: true
YAML
ansible-playbook -i inventory.ini secret-play.yml --vault-password-file .vault-pass
```

</details>

**Check:** the source file is encrypted and the output file is private.

```bash
head -1 secret.yml | grep 'ANSIBLE_VAULT'
test "$(stat -c %a site/db.env)" = 600
```

## Exercise 5: Turn it into a role (advanced)

Move the template task into a role called `app`, with a default port that callers can override.

<details markdown="1">
<summary>Solution</summary>

```bash
ansible-galaxy role init roles/app
mv app.conf.j2 roles/app/templates/
printf 'app_port: 8080\napp_workers: 2\n' > roles/app/defaults/main.yml
cat > roles/app/tasks/main.yml <<'YAML'
- name: Write the configuration
  ansible.builtin.template:
    src: app.conf.j2
    dest: "{{ playbook_dir }}/site/app.conf"
    mode: "0644"
YAML
cat > site.yml <<'YAML'
- name: Configure the app
  hosts: local
  gather_facts: false
  roles:
    - role: app
      app_port: 7000
YAML
ansible-playbook -i inventory.ini site.yml
```

</details>

**Check:**

```bash
grep -x 'port = 7000' site/app.conf
grep -x 'workers = 2' site/app.conf
```

## Clean up

```bash
cd /tmp && rm -rf /tmp/ansible-practice
```

## Go further

- Projects in this repo: [advanced/](https://github.com/tungbq/devops-basics/tree/main/topics/ansible/advanced)
- [Ansible getting started](https://docs.ansible.com/ansible/latest/getting_started/index.html)

## Next: repair something broken

Try the break-and-fix labs: [a playbook that changes something on every run](../../../labs/ansible-changes-on-every-run/README.md).
