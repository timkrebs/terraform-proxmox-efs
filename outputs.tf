output "file_system_id" {
  description = "The Proxmox VM ID of the NFS instance"
  value       = proxmox_virtual_environment_vm.nfs_instance.vm_id
}

output "file_system_name" {
  description = "The VM name of the NFS instance"
  value       = proxmox_virtual_environment_vm.nfs_instance.name
}

output "dns_name" {
  description = "The IP address of the NFS instance (mimics EFS dns_name)"
  value       = local.instance_address
}

output "address" {
  description = "The IP address of the NFS instance"
  value       = local.instance_address
}

output "mount_target" {
  description = "The NFS mount string (address:export_path)"
  value       = "${local.instance_address}:${var.export_path}"
}

output "mount_command" {
  description = "Full mount command for convenience"
  value       = "mount -t nfs4 ${local.instance_address}:${var.export_path} /mnt/efs"
}

output "ssh_connection" {
  description = "SSH connection string for management"
  value       = "${var.ssh_user}@${local.instance_address}"
}
