# Ubuntu 24.04 (Noble) server cloud image — downloaded once onto the Proxmox
# node and reused as the import source for every VM disk.
resource "proxmox_download_file" "ubuntu_noble" {
  content_type = "import"
  datastore_id = var.image_datastore
  node_name    = var.proxmox_node
  url          = var.ubuntu_image_url

  # Rename to *.qcow2 so Proxmox recognises the actual file format for import.
  file_name = "noble-server-cloudimg-amd64.qcow2"
}

resource "proxmox_virtual_environment_vm" "k8s_node" {
  for_each = var.nodes

  name      = each.key
  node_name = var.proxmox_node
  vm_id     = each.value.vmid
  on_boot   = true
  started   = true

  # Safe stop (instead of hard power-off) when destroying, even if the guest
  # agent is slow to come up.
  stop_on_destroy = true

  cpu {
    cores = each.value.cores
    type  = "host"
  }

  memory {
    dedicated = each.value.memory
  }

  disk {
    datastore_id = var.storage
    import_from  = proxmox_download_file.ubuntu_noble.id
    interface    = "virtio0"
    iothread     = true
    discard      = "on"
    size         = each.value.disk
  }

  network_device {
    bridge = var.network_bridge
    model  = "virtio"
  }

  # Ubuntu cloud images ship with qemu-guest-agent; enabling it lets Terraform
  # read VM state (and would allow dynamic IPs if ever used).
  agent {
    enabled = true
  }

  initialization {
    datastore_id = var.storage

    dns {
      servers = var.dns_servers
    }

    ip_config {
      ipv4 {
        address = "${each.value.ip}/${var.network_prefix}"
        gateway = var.network_gateway
      }
    }

    user_account {
      username = var.vm_username
      keys     = [trimspace(file(var.ssh_public_key_path))]
    }
  }

  tags = ["kubernetes", each.value.role]
}