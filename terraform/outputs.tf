output "nodes" {
  description = "Kubernetes nodes for Ansible inventory generation: name => { ip, role, vmid }"
  value = {
    for name, node in var.nodes : name => {
      ip   = node.ip
      role = node.role
      vmid = node.vmid
    }
  }
}

output "ssh" {
  description = "SSH command per node"
  value = {
    for name, node in var.nodes : name => "ssh ${var.vm_username}@${node.ip}"
  }
}