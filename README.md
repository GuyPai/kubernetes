# Kubernetes on Proxmox — Terraform + Ansible

End-to-end infrastructure-as-code project that provisions a Kubernetes cluster
on a local **Proxmox VE** server: **Terraform** creates the VMs, **Ansible**
configures them into a working kubeadm cluster (Kubernetes 1.37, containerd,
Calico CNI), and a **GitHub Actions** pipeline lints, plans, and integration-tests
everything on every push.

Default topology: **1 control plane + 2 workers** (`k8s-cp1` 192.168.1.101,
`k8s-w1` .102, `k8s-w2` .103), Ubuntu 24.04 cloud images, 2 vCPU / 4 GiB /
40 GiB each, static IPs via cloud-init. All sizes and IPs are configurable.

## Repository structure

| Path | Purpose |
|---|---|
| `terraform/` | Proxmox VM provisioning (`bpg/proxmox` provider): cloud image download, VM creation, cloud-init, static IPs, SSH key injection. See [`terraform/README.md`](terraform/README.md) |
| `ansible/` | Cluster configuration playbooks: node prep, `kubeadm init`, worker joins, Calico install, verification. Idempotent. See [`ansible/README.md`](ansible/README.md) |
| `scripts/gen_inventory.py` | Generates `ansible/inventory.ini` from `terraform output -json` |
| `Makefile` | Top-level workflow shortcuts (`init`, `plan`, `apply`, `deploy`, `verify`, ...) |
| `.github/workflows/ci-cd.yml` | CI/CD pipeline (lint, plan, syntax checks, full integration test on `main`) |

## Prerequisites

- Terraform >= 1.6 and Ansible >= 9 (with `ansible-core`)
- Python 3 for the inventory generator
- A reachable Proxmox VE server with an API token
- An SSH key pair for VM access (public key injected via cloud-init)

## Quick start

```sh
# 1. Configure Terraform variables
cp terraform/terraform.tfvars.example terraform/terraform.tfvars  # adjust values
export PROXMOX_VE_API_TOKEN="terraform@pve!k8s=<secret>"           # token via env, never on disk
# set ssh_public_key_path in your tfvars

# 2. Create the VMs
make init
make apply

# 3. Generate the Ansible inventory and deploy the cluster
make inventory
make deploy        # prepare_nodes -> init CP -> join workers -> calico -> verify

# 4. Verify / tear down
make verify
make destroy
```

All playbooks are idempotent — re-running `make deploy` is safe. The control
plane keeps its default `control-plane` taint, so workloads run on the workers.

## CI/CD

The GitHub Actions workflow (`.github/workflows/ci-cd.yml`) runs on pushes and
pull requests touching `terraform/` or `ansible/`:

- **Terraform Lint** — `fmt -check` + `validate`
- **Ansible Lint** — `ansible-lint` on all playbooks
- **Terraform Plan** — on pull requests
- **Ansible Syntax Check** — `--syntax-check` on all playbooks
- **Integration Test** — on `main`: full `terraform apply` → cluster deploy →
  `terraform destroy` (always cleaned up)
- **Documentation Check** — verifies key docs/config files exist

Required repository secrets for the plan/integration jobs: `PROXMOX_URL`,
`PROXMOX_USER`, `PROXMOX_PASSWORD`.

## Security notes

- `terraform.tfvars` (secrets/credentials) and `terraform.tfstate` (may
  contain sensitive data) are **gitignored** — never commit them.
- The Proxmox API token is passed via the `PROXMOX_VE_API_TOKEN` environment
  variable, not stored in files.
- The generated Ansible inventory is gitignored and regenerated from
  Terraform outputs.