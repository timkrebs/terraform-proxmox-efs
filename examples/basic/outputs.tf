output "file_system_id" {
  description = "NFS file system VM ID"
  value       = module.efs.file_system_id
}

output "dns_name" {
  description = "NFS server address"
  value       = module.efs.dns_name
}

output "mount_target" {
  description = "NFS mount target string"
  value       = module.efs.mount_target
}

output "mount_command" {
  description = "Full mount command"
  value       = module.efs.mount_command
}

output "ssh_connection" {
  description = "SSH connection for management"
  value       = module.efs.ssh_connection
}
