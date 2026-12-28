# Common issues

## /bin/bash^M: no such file or directory

- Run `sed -i -e 's/\r$//' scriptname.sh`

## Openstack install

- Error: create: failed to create: secrets "sh.helm.release.v1.rook-ceph-cluster.v1" is forbidden: unable to create new content in namespace ceph because it is being terminated (Unresolved)

## Namespace "stuck" as Terminating, How I removed it

- https://stackoverflow.com/questions/52369247/namespace-stuck-as-terminating-how-i-removed-it
- https://www.ibm.com/docs/en/cloud-private/3.1.1?topic=console-namespace-is-stuck-in-terminating-state
