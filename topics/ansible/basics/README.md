# Ansible basics

An inventory, a playbook, a template and a handler, all on your own machine.

## Install Ansible

Follow the [installation guide](https://docs.ansible.com/ansible/latest/installation_guide/intro_installation.html), or use a throwaway container:

```bash
cd topics/ansible/basics
docker run --rm -it -v "$PWD":/lab -w /lab python:3.12-slim bash
pip install ansible-core
```

## 1. Ad-hoc commands

Run one module without writing a playbook:

```bash
ansible -i inventory.ini web -m ping
ansible -i inventory.ini web -a "uname -r"
```

## 2. Run the playbook

Preview the changes first, then apply them:

```bash
ansible-playbook -i inventory.ini playbook.yml --check --diff
ansible-playbook -i inventory.ini playbook.yml
```

## 3. Idempotence

Run the same command again:

```bash
ansible-playbook -i inventory.ini playbook.yml
```

The summary says `changed=0`, and the handler does not run. A playbook describes the wanted state, so repeating it is safe.

## 4. Change a variable

```bash
ansible-playbook -i inventory.ini playbook.yml -e app_port=9090 --diff
```

Only the configuration file changes, and the handler runs.

## What to read

| File | Role |
|---|---|
| [inventory.ini](./inventory.ini) | Which machines, in which groups, with which variables |
| [playbook.yml](./playbook.yml) | What the machines should look like |
| [app.conf.j2](./app.conf.j2) | A Jinja2 template filled with variables |

Next: [helloworld](./helloworld/) and the [advanced examples](../advanced/).
