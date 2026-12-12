
variable "location" {
  description = "Azure region for the lab infrastructure"
  type        = string
  default     = "germanywestcentral"
}

variable "project_name" {
  description = "Project name used for resource naming"
  type        = string
  default     = "pbx-migration"
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "lab"
}

variable "vm_size" {
  description = "Azure virtual machine size"
  type        = string
  default     = "Standard_B2s"
}

variable "admin_username" {
  description = "Linux VM administrator username"
  type        = string
  default     = "azureadmin"
}

variable "ssh_public_key" {
  description = "SSH public key for VM authentication"
  type        = string
}

variable "allowed_source_ip" {
  description = "Trusted public IPv4 address in CIDR notation"
  type        = string
}
