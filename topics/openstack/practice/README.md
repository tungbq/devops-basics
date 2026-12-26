# OpenStack practice

Create networks, servers and volumes with the `openstack` command.

> **Not verified:** these steps need a running OpenStack cloud, so our tests have not run them. If something has changed, please open an issue.

**You need:** a throwaway cloud, for example [DevStack](https://docs.openstack.org/devstack/latest/) on a spare virtual machine (8 GB of memory or more). Never install DevStack on a machine you care about. Load your credentials first (`source openrc`).

DevStack's default names are used below: image `cirros-*` and external network `public`.

```bash
IMAGE=$(openstack image list -f value -c Name | grep -i cirros | head -1)
```

## Exercise 1: Network and subnet (beginner)

<details markdown="1">
<summary>Solution</summary>

```bash
openstack network create practice-net
openstack subnet create practice-subnet --network practice-net --subnet-range 10.10.0.0/24
openstack router create practice-router
openstack router set practice-router --external-gateway public
openstack router add subnet practice-router practice-subnet
```

</details>

**Check:** `openstack subnet show practice-subnet` shows `10.10.0.0/24`.

## Exercise 2: Keys and firewall rules (beginner)

<details markdown="1">
<summary>Solution</summary>

```bash
ssh-keygen -q -t ed25519 -N '' -f practice-key
openstack keypair create --public-key practice-key.pub practice
openstack security group create practice-sg
openstack security group rule create practice-sg --protocol tcp --dst-port 22
```

</details>

**Check:** `openstack security group rule list practice-sg` shows port 22.

## Exercise 3: Boot a server (intermediate)

<details markdown="1">
<summary>Solution</summary>

```bash
openstack server create vm1 --image "$IMAGE" --flavor m1.tiny --network practice-net \
  --key-name practice --security-group practice-sg --wait
```

</details>

**Check:** `openstack server show vm1 -f value -c status` prints `ACTIVE`.

## Exercise 4: Floating IP (intermediate)

<details markdown="1">
<summary>Solution</summary>

```bash
IP=$(openstack floating ip create public -f value -c floating_ip_address)
openstack server add floating ip vm1 "$IP"
ssh -i practice-key cirros@"$IP" hostname
```

</details>

**Check:** the command prints `vm1`.

## Exercise 5: Attach a volume (advanced)

<details markdown="1">
<summary>Solution</summary>

```bash
openstack volume create data --size 1
openstack server add volume vm1 data
```

</details>

**Check:** a new disk appears in the server (`ssh ... lsblk`).

## Clean up

```bash
openstack server delete vm1 --wait
openstack volume delete data
openstack floating ip delete "$IP"
openstack router remove subnet practice-router practice-subnet
openstack router delete practice-router
openstack network delete practice-net
openstack security group delete practice-sg
openstack keypair delete practice
rm -f practice-key practice-key.pub
```
