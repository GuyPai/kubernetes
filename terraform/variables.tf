variable "proxmox_endpoint" {
  description = "Proxmox VE API endpoint (do not include /api2/json)"
  type        = string
  default     = "https://192.168.1.10:8006"
}

variable "proxmox_node" {
  description = "Proxmox node name where the VMs are created"
  type        = string
  default     = "pve"
}

variable "proxmox_token_id" {
  description = "Proxmox API token ID (user@realm!tokenname). Leave empty to use PROXMOX_VE_* environment variables instead."
  type        = string
  default     = ""
  sensitive   = true
}

variable "proxmox_token_secret" {
  description = "Proxmox API token secret. Leave empty to use PROXMOX_VE_* environment variables instead."
  type        = string
  default     = ""
  sensitive   = true
}

variable "proxmox_insecure" {
  description = "Skip TLS verification of the Proxmox API certificate (self-signed homelab setups)"
  type        = bool
  default     = true
}

variable "ssh_public_key_path" {
  description = "Absolute path to the SSH public key injected into all VMs (Terraform does not expand ~)"
  type        = string
}

variable "vm_username" {
  description = "Admin user created on every VM (has passwordless sudo in Ubuntu cloud images)"
  type        = string
  default     = "ubuntu"
}

variable "nodes" {
  description = "Kubernetes nodes: name => { vmid, ip (without prefix), cores, memory (MB), disk (GB), role }"
  type = map(object({
    vmid   = number
    ip     = string
    cores  = number
    memory = number
    disk   = number
    role   = string
  }))
  default = {
    "k8s-cp1" = { vmid = 201, ip = "192.168.1.101", cores = 2, memory = 4096, disk = 40, role = "control-plane" }
    "k8s-w1"  = { vmid = 202, ip = "192.168.1.102", cores = 2, memory = 4096, disk = 40, role = "worker" }
    "k8s-w2"  = { vmid = 203, ip = "192.168.1.103", cores = 2, memory = 4096, disk = 40, role = "worker" }
  }

  validation {
    condition     = alltrue([for _, v in var.nodes : contains(["control-plane", "worker"], v.role)])
    error_message = "Every node role must be either \"control-plane\" or \"worker\"."
  }
}

variable "network_bridge" {
  description = "Proxmox bridge the VM NICs attach to"
  type        = string
  default     = "vmbr0"
}

variable "network_prefix" {
  description = "CIDR prefix length for the static VM addresses"
  type        = number
  default     = 24
}

variable "network_gateway" {
  description = "Gateway for the VM network"
  type        = string
  default     = "192.168.1.1"
}

variable "dns_servers" {
  description = "DNS servers configured via cloud-init on every VM"
  type        = list(string)
  default     = ["1.1.1.1", "8.8.8.8"]
}

variable "storage" {
  description = "Proxmox storage for VM disks and the cloud-init drive"
  type        = string
  default     = "local-lvm"
}

variable "image_datastore" {
  description = "Datastore where the downloaded Ubuntu cloud image is stored"
  type        = string
  default     = "local"
}

variable "ubuntu_image_url" {
  description = "Ubuntu cloud image URL (24.04 noble server, amd64)"
  type        = string
  default     = "https://cloud-images.ubuntu.com/noble/current/noble-server-cloudimg-amd64.img"
}