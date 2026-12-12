
output "resource_group_name" {
  description = "Name of the deployed resource group"
  value       = azurerm_resource_group.main.name
}

output "vm_name" {
  description = "Name of the Asterisk virtual machine"
  value       = azurerm_linux_virtual_machine.pbx.name
}

output "public_ip_address" {
  description = "Public IP address of the Asterisk PBX"
  value       = azurerm_public_ip.pbx.ip_address
}

output "private_ip_address" {
  description = "Private IP address of the Asterisk PBX"
  value       = azurerm_network_interface.pbx.private_ip_address
}

output "ssh_command" {
  description = "SSH connection command"
  value       = "ssh ${var.admin_username}@${azurerm_public_ip.pbx.ip_address}"
}

output "sip_server" {
  description = "SIP server address for softphone configuration"
  value       = "${azurerm_public_ip.pbx.ip_address}:5060"
}
