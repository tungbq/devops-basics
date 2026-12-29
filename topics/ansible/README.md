# Ansible

Ansible sets up servers from a text file: packages, users, settings, services. One server or five hundred, always the same way, and without installing anything on them first.

<!-- tested -->

## In short

You write down how a server should look in a **playbook**. Ansible connects with SSH, checks each point, and changes only what is different. Run it a second time and it changes nothing. This is called **idempotent**, and it is the most important idea in Ansible: you can run a playbook any time without fear.

```mermaid
flowchart LR
  P[Playbook] --> C[Your computer]
  I[Inventory] --> C
  C -- SSH --> H1[Web server]
  C -- SSH --> H2[Database server]
  P -. uses .-> M[Roles and modules]
```

| Word | Meaning |
| :-- | :-- |
| **Inventory** | The list of your servers, in groups such as `web` and `db` |
| **Playbook** | What to do on which group, in order |
| **Task** | One point on the list, for example "this package is installed" |
| **Module** | The tool a task uses: `apt`, `copy`, `service`, `user` |
| **Handler** | A task that runs only if something changed, such as restarting a service |
| **Role** | A folder with tasks, files and settings that you can use again |

## Try it

You need [Ansible](https://docs.ansible.com/ansible/latest/installation_guide/intro_installation.html). This lesson sets up a folder on your own computer, so you need no server:

```bash
rm -rf /tmp/ansible-lesson && mkdir /tmp/ansible-lesson && cd /tmp/ansible-lesson
cat > playbook.yml <<'YAML'
- name: Set up the shop
  hosts: localhost
  connection: local
  gather_facts: false
  vars:
    port: 8080
  tasks:
    - name: The folder for settings exists
      ansible.builtin.file:
        path: /tmp/ansible-lesson/etc
        state: directory
        mode: "0755"

    - name: The settings are right
      ansible.builtin.copy:
        dest: /tmp/ansible-lesson/etc/shop.conf
        content: "port={{ port }}\n"
        mode: "0644"
      notify: Restart the shop

  handlers:
    - name: Restart the shop
      ansible.builtin.debug:
        msg: A real playbook restarts the service here
YAML
ansible-playbook playbook.yml
```

It says `changed=3`: the folder, the file, and the restart. Run it again:

```bash
ansible-playbook playbook.yml | grep 'changed=0'
```

Nothing to do, so nothing is restarted. Now ask what **would** change with another port, without doing it:

```bash
ansible-playbook playbook.yml -e port=9090 --check --diff
```

```text
-port=8080
+port=9090
```

`--check --diff` is the seat belt. Use it before every change on a real server.

## Commands for every day

```sh
ansible all -i inventory.ini -m ping                # can I reach all servers?
ansible web -i inventory.ini -a "uptime"            # one command on a group
ansible-playbook -i inventory.ini site.yml --check --diff
ansible-playbook -i inventory.ini site.yml --limit web1   # one server first
ansible-playbook -i inventory.ini site.yml --tags config  # only a part
ansible-vault encrypt_string 'S3cret' --name db_password  # a password that may go into Git
ansible-doc ansible.builtin.copy                    # help for a module
ansible-lint                                        # find bad habits
```

## Mistakes that hurt

| Mistake | What happens | Better |
| :-- | :-- | :-- |
| `shell` and `command` for everything | Every run says "changed", and you no longer see real changes | The module for the job. See [this lab](../../labs/ansible-changes-on-every-run/README.md) |
| All servers at once | One mistake breaks all of them | `--limit` first, or `serial: 1` in the playbook |
| Passwords as plain text in variables | Everybody with the repository can read them | `ansible-vault`, or [Vault](../vault/README.md) |
| Changes by hand on the server | The next run removes them, or the servers slowly differ | Change the playbook, and run it regularly |
| `ignore_errors: true` | The server is half ready, and the run is green | `failed_when`, and say what an error is |

## Ansible or Terraform?

[Terraform](../terraform/README.md) creates the server. Ansible sets up what is inside. Many teams use both. If all your apps run in containers, you need less of Ansible, but the servers under them still have to be set up and updated.

## Learn more

- **Exercises with solutions:** [practice](./practice/README.md)
- **Repair something broken:** [changed on every run](../../labs/ansible-changes-on-every-run/README.md)
- **More examples:** [hello world](./basics/helloworld/), [advanced](./advanced/README.md), [secure a Linux server](https://devopsproject.tungbq.dev/case-studies/ansible-secure-linux-server/)
- **Official:** [getting started](https://docs.ansible.com/ansible/latest/getting_started/index.html), [all modules](https://docs.ansible.com/ansible/latest/collections/index_module.html), [tips](https://docs.ansible.com/ansible/latest/tips_tricks/ansible_tips_tricks.html)
- **Books:** _Ansible for DevOps_ by Jeff Geerling (Leanpub). _Ansible: Up and Running_ by Bas Meijer, Lorin Hochstein and René Moser (O'Reilly)
