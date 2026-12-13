# Ansible — Kubernetes cluster configuration

Configures the VMs created by `terraform/` into a working kubeadm cluster
(Kubernetes 1.37 line, containerd, Calico v3.33.1).

## Usage

```sh
# from the repo root, after `terraform apply`:
make inventory   # generate inventory.ini from terraform outputs
make deploy      # prepare nodes -> init CP -> join workers -> calico -> verify
make verify      # re-run verification only
```

`ansible.cfg` sets `remote_user = ubuntu` and the SSH key
(`~/.ssh/k8s_cluster_ed25519`); the inventory maps hostnames to static IPs
(`k8s-cp1` 192.168.1.101, `k8s-w1` .102, `k8s-w2` .103).

## Playbooks

| Playbook | Purpose |
|---|---|
| `playbooks/prepare_nodes.yml` | hostname, swap off, kernel modules, sysctl, containerd (SystemdCgroup), kubeadm/kubelet/kubectl from pkgs.k8s.io (held) |
| `playbooks/init_control_plane.yml` | `kubeadm init` (pod CIDR 192.168.0.0/16), admin kubeconfig, wait for Ready |
| `playbooks/join_workers.yml` | generates a join token on the CP and joins workers (idempotent) |
| `playbooks/install_calico.yml` | applies the pinned Calico manifest, waits for Ready |
| `playbooks/verify.yml` | node/pod health, nginx smoke test, fetches admin.conf to `~/.kube/config` |
| `playbooks/cluster.yml` | orchestrates all of the above in order |

All playbooks are idempotent: re-running is safe (init/join are guarded by
`creates:` markers, package holds and config files are declarative).

## Key variables (`group_vars/all.yml`)

| Variable | Default | Purpose |
|---|---|---|
| `k8s_minor` / `k8s_package_version` | `1.37` / `1.37.*` | Kubernetes line to install |
| `pod_network_cidr` | `192.168.0.0/16` | Must match the Calico manifest |
| `calico_version` | `v3.33.1` | Pinned Calico release |

Note: the control plane keeps its default `control-plane` taint, so workloads
run on the workers. Remove the taint manually if you want the CP schedulable.