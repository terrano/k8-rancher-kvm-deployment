terraform {
  required_providers {
    libvirt = {
      source = "dmacvicar/libvirt"
    }
  }
}

provider "libvirt" {
  uri = "qemu+ssh://ihor@${var.libvirt_provider}/system"
}

resource "libvirt_volume" "master_vm_disk" {
  count            = var.master_vm_count
  name             = "master_vm_disk_${count.index}.qcow2"
  base_volume_name = var.base_image
  size             = var.master_disk_size * 1024 * 1024 * 1024
  format           = "qcow2"
  pool             = "rancher"
}

resource "libvirt_volume" "worker_vm_disk" {
  count            = var.worker_vm_count
  name             = "worker_vm_disk_${count.index}.qcow2"
  base_volume_name = var.base_image
  format           = "qcow2"
  pool             = "rancher"
}

resource "libvirt_volume" "manager_vm_disk" {
  count            = var.manager_vm_count
  name             = "manager_vm_disk_${count.index}.qcow2"
  base_volume_name = var.base_image
  size             = var.master_disk_size * 1024 * 1024 * 1024
  format           = "qcow2"
  pool             = "rancher"
}

resource "libvirt_domain" "master_vm" {
  count  = var.master_vm_count
  name   = "master_vm_${count.index}"
  memory = var.master_memory
  vcpu   = var.vm_vcpus

  qemu_agent = true

  disk {
    volume_id = libvirt_volume.master_vm_disk[count.index].id
  }

  network_interface {
    hostname = "master_vm_${count.index}"
    bridge   = var.vm_iface
    mac      = "52:54:00:6e:aa:${count.index}${count.index}"
  }

  console {
    type        = "pty"
    target_port = "0"
    target_type = "virtio"
  }

  boot_device {
    dev = ["hd"]
  }
}

resource "libvirt_domain" "worker_vm" {
  count  = var.worker_vm_count
  name   = "worker_vm${count.index}"
  memory = var.worker_memory
  vcpu   = var.vm_vcpus

  qemu_agent = true

  disk {
    volume_id = libvirt_volume.worker_vm_disk[count.index].id
  }

  network_interface {
    hostname = "vm${count.index}"
    bridge   = var.vm_iface
    mac      = "52:54:00:6e:bb:${count.index}${count.index}"
  }

  console {
    type        = "pty"
    target_port = "0"
    target_type = "virtio"
  }

  boot_device {
    dev = ["hd"]
  }
}

resource "libvirt_domain" "manager_vm" {
  count  = var.manager_vm_count
  name   = "manager_vm_${count.index}"
  memory = var.master_memory
  vcpu   = var.vm_vcpus

  qemu_agent = true

  disk {
    volume_id = libvirt_volume.manager_vm_disk[count.index].id
  }

  network_interface {
    hostname = "manager_vm_${count.index}"
    bridge   = var.vm_iface
    mac      = "52:54:00:6e:cc:${count.index}${count.index}"
  }

  console {
    type        = "pty"
    target_port = "0"
    target_type = "virtio"
  }

  boot_device {
    dev = ["hd"]
  }
}
