# VirtualBox practice

Manage virtual machines from the command line with `VBoxManage`.

> **Not verified:** VirtualBox needs a host that our test machine (ARM Linux) does not provide, so these steps have not been run. If something has changed, please open an issue.

**You need:** [VirtualBox](https://www.virtualbox.org/wiki/Downloads) and about 10 GB of free disk. For exercises 3 to 5, install Linux in the VM from an ISO first.

## Exercise 1: Create a VM (beginner)

<details markdown="1">
<summary>Solution</summary>

```bash
VBoxManage createvm --name practice --ostype Ubuntu_64 --register
VBoxManage modifyvm practice --memory 2048 --cpus 2 --nic1 nat
```

</details>

**Check:** `VBoxManage showvminfo practice` shows 2048 MB and 2 CPUs.

## Exercise 2: Add a disk (beginner)

<details markdown="1">
<summary>Solution</summary>

```bash
VBoxManage createmedium disk --filename practice.vdi --size 10000
VBoxManage storagectl practice --name SATA --add sata
VBoxManage storageattach practice --storagectl SATA --port 0 --device 0 --type hdd --medium practice.vdi
```

</details>

**Check:** the disk appears in `VBoxManage showvminfo practice`.

## Exercise 3: Reach it over SSH (intermediate)

With the VM powered off, forward a host port to port 22.

<details markdown="1">
<summary>Solution</summary>

```bash
VBoxManage modifyvm practice --natpf1 'ssh,tcp,127.0.0.1,2222,,22'
VBoxManage startvm practice --type headless
ssh -p 2222 <user>@127.0.0.1
```

</details>

**Check:** you get a shell in the VM.

## Exercise 4: Snapshot and restore (intermediate)

<details markdown="1">
<summary>Solution</summary>

```bash
VBoxManage snapshot practice take clean
# break something in the VM, then:
VBoxManage controlvm practice poweroff
VBoxManage snapshot practice restore clean
```

</details>

**Check:** the damage is gone after starting the VM.

## Exercise 5: Clone (advanced)

Make a second machine from the snapshot without copying the whole disk.

<details markdown="1">
<summary>Solution</summary>

```bash
VBoxManage clonevm practice --snapshot clean --options link --name practice-2 --register
```

</details>

**Check:** `VBoxManage list vms` shows both.

## Clean up

```bash
VBoxManage unregistervm practice-2 --delete
VBoxManage unregistervm practice --delete
```
