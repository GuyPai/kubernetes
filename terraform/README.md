# Terraform — Kubernetes VMs on Proxmox

Creates the cluster VMs on a local Proxmox VE server using the
[bpg/proxmox](https://registry.terraform.io/providers/bpg/proxmox) provider.

## Usage

```sh
cp terraform.tfvars.example terraform.tfvars   # adjust values (gitignored)
# API token via environment (recommended, never written to disk):
export PROXMOX_VE_API_TOKEN="terraform@pve!k8s=<secret>"

terraform init
terraform plan
terraform apply
```

Or from the repo root: `make init plan apply`.

## What it creates

- `proxmox_download_file.ubuntu_noble` — Ubuntu 24.04 cloud image, downloaded once.
- `proxmox_virtual_environment_vm.k8s_node` — one VM per entry in the `nodes`
  variable (default: `k8s-cp1` 192.168.1.101, `k8s-w1` .102, `k8s-w2` .103),
  2 vCPU / 4 GiB / 40 GiB on `local-lvm`, static IPs via cloud-init, SSH key
  injected from `ssh_public_key_path`.

## Key variables (see `variables.tf` / `terraform.tfvars.example`)

| Variable | Default | Purpose |
|---|---|---|
| `proxmox_endpoint` | `https://192.168.1.10:8006` | PVE API endpoint |
| `proxmox_node` | `pve` | Target node |
| `nodes` | 1 CP + 2 workers | VM IDs, IPs, sizing, roles |
| `network_bridge` | `vmbr0` | Bridge for VM NICs |
| `network_gateway` / `network_prefix` | `192.168.1.1` / `24` | Static IP scheme |
| `storage` | `local-lvm` | VM disk datastore |
| `ssh_public_key_path` | *(required)* | Public key injected into VMs |

After `apply`, run `make inventory` (repo root) to generate the Ansible
inventory from Terraform outputs.