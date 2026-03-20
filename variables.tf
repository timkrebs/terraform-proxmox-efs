################################################################################
# Instance Identity
################################################################################

variable "identifier" {
  type        = string
  description = "Name of the NFS instance (used as VM name)"
}

variable "vm_id" {
  type        = number
  default     = null
  description = "Proxmox VM ID (auto-assigned if not specified)"
}

################################################################################
# Instance Class
################################################################################

variable "instance_class" {
  type        = string
  description = "Instance class defining CPU and memory (e.g., 'efs.t3.small', 'efs.t3.medium')"
  default     = "efs.t3.small"

  validation {
    condition     = contains(["efs.t3.small", "efs.t3.medium", "efs.t3.large", "efs.t3.xlarge", "efs.t3.2xlarge", "custom"], var.instance_class)
    error_message = "instance_class must be one of: efs.t3.small, efs.t3.medium, efs.t3.large, efs.t3.xlarge, efs.t3.2xlarge, custom."
  }
}

variable "custom_cores" {
  type        = number
  default     = null
  description = "CPU cores (only used when instance_class = 'custom')"
}

variable "custom_memory" {
  type        = number
  default     = null
  description = "Memory in MB (only used when instance_class = 'custom')"
}

variable "cpu_type" {
  type        = string
  description = "CPU type for the VM (see Proxmox documentation for available types)"
  default     = "x86-64-v2-AES"
}

################################################################################
# Storage
################################################################################

variable "allocated_storage" {
  type        = number
  description = "Disk size in GB for NFS storage"
  default     = 50
}

variable "storage_pool" {
  type        = string
  description = "Proxmox storage pool for the VM disk"
  default     = "local-lvm"
}

variable "snippets_storage" {
  type        = string
  description = "Proxmox storage for cloud-init snippets (must support 'snippets' content type)"
  default     = "local"
}

################################################################################
# NFS Configuration
################################################################################

variable "export_path" {
  type        = string
  description = "Path to export via NFS"
  default     = "/mnt/efs"
}

variable "allowed_cidrs" {
  type        = list(string)
  description = "CIDRs allowed to mount the NFS share"
  default     = ["0.0.0.0/0"]
}

variable "nfs_options" {
  type        = string
  description = "NFS export options"
  default     = "rw,sync,no_subtree_check,no_root_squash"
}

################################################################################
# Proxmox Target
################################################################################

variable "target_node" {
  type        = string
  description = "Proxmox node to deploy the VM on"
}

variable "template_id" {
  type        = number
  description = "VM template ID to clone from (must have cloud-init and qemu-guest-agent)"
}

################################################################################
# Network
################################################################################

variable "ip_address" {
  type        = string
  description = "Static IP in CIDR notation (e.g., '192.168.1.73/24')"

  validation {
    condition     = can(cidrhost(var.ip_address, 0))
    error_message = "ip_address must be a valid CIDR notation (e.g., '192.168.1.73/24')."
  }
}

variable "gateway" {
  type        = string
  description = "Network gateway IP address"

  validation {
    condition     = can(regex("^(\\d{1,3}\\.){3}\\d{1,3}$", var.gateway))
    error_message = "gateway must be a valid IPv4 address (e.g., '192.168.1.1')."
  }
}

variable "network_bridge" {
  type        = string
  description = "Proxmox network bridge"
  default     = "vmbr0"
}

################################################################################
# SSH / Cloud-Init
################################################################################

variable "ssh_user" {
  type        = string
  description = "Cloud-init user for SSH access"
  default     = "ubuntu"
}

variable "ssh_public_keys" {
  type        = list(string)
  description = "SSH public keys for VM access"
}

################################################################################
# Tags
################################################################################

variable "tags" {
  type        = map(string)
  description = "Tags to apply to the VM (converted to Proxmox tag list)"
  default     = {}
}
