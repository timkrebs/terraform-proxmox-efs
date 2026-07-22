################################################################################
# Unit tests (plan mode, mocked provider) - no Proxmox connection required
################################################################################

mock_provider "proxmox" {}

variables {
  identifier      = "shared-fs"
  target_node     = "pve"
  template_id     = 9000
  ip_address      = "192.168.1.73/24"
  gateway         = "192.168.1.1"
  ssh_public_keys = ["ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAITestKeyForUnitTests test@example.com"]
}

################################################################################
# Instance class -> CPU/memory mapping
################################################################################

run "default_instance_class_maps_to_2c_2g" {
  command = plan

  assert {
    condition     = local.vm_cores == 2 && local.vm_memory == 2048
    error_message = "efs.t3.small must map to 2 cores / 2048 MB."
  }
}

run "xlarge_instance_class_maps_to_4c_16g" {
  command = plan

  variables {
    instance_class = "efs.t3.xlarge"
  }

  assert {
    condition     = local.vm_cores == 4 && local.vm_memory == 16384
    error_message = "efs.t3.xlarge must map to 4 cores / 16384 MB."
  }
}

run "custom_instance_class_uses_custom_sizing" {
  command = plan

  variables {
    instance_class = "custom"
    custom_cores   = 6
    custom_memory  = 12288
  }

  assert {
    condition     = local.vm_cores == 6 && local.vm_memory == 12288
    error_message = "custom instance class must use custom_cores/custom_memory."
  }
}

################################################################################
# VM resource configuration
################################################################################

run "vm_uses_virtio_disk_and_network" {
  command = plan

  assert {
    condition     = one(proxmox_virtual_environment_vm.nfs_instance.disk).interface == "virtio0"
    error_message = "Disk interface must be virtio0 to stay consistent with the sibling proxmox modules."
  }

  assert {
    condition     = one(proxmox_virtual_environment_vm.nfs_instance.network_device).model == "virtio"
    error_message = "Network device model must be virtio."
  }
}

run "allocated_storage_and_pool_are_wired_through" {
  command = plan

  variables {
    allocated_storage = 500
    storage_pool      = "fast-lvm"
  }

  assert {
    condition     = one(proxmox_virtual_environment_vm.nfs_instance.disk).size == 500
    error_message = "Disk size must follow var.allocated_storage."
  }

  assert {
    condition     = one(proxmox_virtual_environment_vm.nfs_instance.initialization).datastore_id == "fast-lvm"
    error_message = "initialization.datastore_id must follow storage_pool."
  }
}

run "cloud_init_snippet_is_named_after_identifier" {
  command = plan

  assert {
    condition     = one(proxmox_virtual_environment_file.cloud_init.source_raw).file_name == "shared-fs-cloud-init.yaml"
    error_message = "Snippet file name must be derived from the identifier."
  }
}

run "tags_are_lowercased_into_proxmox_list_form" {
  command = plan

  variables {
    tags = {
      Environment = "Prod"
      Owner       = "Platform"
    }
  }

  assert {
    condition     = contains(local.tag_list, "environment-prod")
    error_message = "Tag map entries must become lowercase 'key-value' strings."
  }

  assert {
    condition     = length(local.tag_list) == 2
    error_message = "Every tag map entry must produce exactly one tag string."
  }
}

################################################################################
# Outputs
################################################################################

run "address_strips_cidr_suffix" {
  command = plan

  assert {
    condition     = output.address == "192.168.1.73" && output.dns_name == "192.168.1.73"
    error_message = "address and dns_name must strip the CIDR prefix."
  }
}

run "mount_target_uses_default_export_path" {
  command = plan

  assert {
    condition     = output.mount_target == "192.168.1.73:/mnt/efs"
    error_message = "mount_target must be address:export_path, got ${output.mount_target}."
  }
}

run "mount_target_follows_custom_export_path" {
  command = plan

  variables {
    export_path = "/srv/exports/data"
  }

  assert {
    condition     = output.mount_target == "192.168.1.73:/srv/exports/data"
    error_message = "mount_target must follow a custom export_path."
  }

  assert {
    condition     = output.mount_command == "mount -t nfs4 192.168.1.73:/srv/exports/data /mnt/efs"
    error_message = "mount_command must embed the custom export path."
  }
}

################################################################################
# Input validation (negative tests)
################################################################################

run "rejects_unsupported_instance_class" {
  command = plan

  variables {
    instance_class = "efs.m5.large"
  }

  expect_failures = [var.instance_class]
}

run "rejects_ip_without_cidr_suffix" {
  command = plan

  variables {
    ip_address = "192.168.1.73"
  }

  expect_failures = [var.ip_address]
}

run "rejects_malformed_gateway" {
  command = plan

  variables {
    gateway = "not-an-ip"
  }

  expect_failures = [var.gateway]
}
