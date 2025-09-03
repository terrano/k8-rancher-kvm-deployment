variable "libvirt_provider" {
  type = string
  default = "192.168.5.200"
}

variable "manager_vm_count" {
  type    = number
  default = 1
}

variable "master_vm_count" {
  type    = number
  default = 2
}

variable "worker_vm_count" {
  type    = number
  default = 3
}

variable "master_memory" {
  type    = number
  default = 4096
}

variable "master_disk_size" {
  type    = number
  default = 20
}

variable "worker_memory" {
  type    = number
  default = 4096
}

variable "vm_vcpus" {
  type    = number
  default = 2
}

variable "vm_iface" {
  default = "br1"
}

variable "base_image" {
  type    = string
  default = "u2404_dhcp.qcow2"
}

locals {
  ansible_inventory = <<EOT
[manager]
${join("\n", [
  for vm in libvirt_domain.manager_vm :
  "${try(vm.network_interface[0].addresses[0], "IP not available yet")}"
  ])}

[master]
${join("\n", [
  for vm in libvirt_domain.master_vm :
  "${try(vm.network_interface[0].addresses[0], "IP not available yet")}"
  ])}

[workers]
${join("\n", [
  for vm in libvirt_domain.worker_vm :
  "${try(vm.network_interface[0].addresses[0], "IP not available yet")}"
  ])}

[all]
${join("\n", [
  for vm in libvirt_domain.master_vm :
  "${try(vm.network_interface[0].addresses[0], "IP not available yet")}"
  ])}
${join("\n", [
  for vm in libvirt_domain.worker_vm :
  "${try(vm.network_interface[0].addresses[0], "IP not available yet")}"
  ])}
${join("\n", [
  for vm in libvirt_domain.manager_vm :
  "${try(vm.network_interface[0].addresses[0], "IP not available yet")}"
])}
  
EOT
}