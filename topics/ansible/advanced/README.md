# Ansible beyond the basics

Playbooks that read files and host details, a project built from roles, and Ansible in a container.

| Example | What it shows |
|---|---|
| [ping-google.yaml](./ping-google.yaml) | The `ping` module. It checks that Ansible can run on the host, it does not send a network ping |
| [check-stats.yaml](./check-stats.yaml) | Reading files on the host and printing CPU and memory details |
| [projects/sample_project](./projects/sample_project/) | A playbook split into roles |
| [with-docker](https://github.com/tungbq/devops-basics/tree/main/topics/ansible/advanced/with-docker) | Running the playbooks from a container, without installing Ansible |

```bash
cd topics/ansible/advanced
ansible-playbook check-stats.yaml

# The project with roles
cd projects/sample_project
ansible-playbook -i inventory.ini main.yml
```

New to Ansible? Start with the [basics](../basics/).
