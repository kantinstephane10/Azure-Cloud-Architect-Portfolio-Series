output "resource_group_name" {
  description = "Name of the resource group holding the foundation."
  value       = azurerm_resource_group.prod.name
}

output "virtual_network_id" {
  description = "Resource ID of the virtual network."
  value       = azurerm_virtual_network.prod.id
}

output "subnet_ids" {
  description = "Map of subnet name to resource ID."
  value       = { for name, subnet in azurerm_subnet.this : name => subnet.id }
}

output "storage_account_name" {
  description = "Name of the storage account."
  value       = azurerm_storage_account.prod.name
}

output "recovery_services_vault_name" {
  description = "Name of the Recovery Services vault."
  value       = azurerm_recovery_services_vault.prod.name
}

output "log_analytics_workspace_id" {
  description = "Resource ID of the Log Analytics workspace."
  value       = azurerm_log_analytics_workspace.prod.id
}

output "bastion_host_id" {
  description = "Resource ID of the Azure Bastion host."
  value       = azurerm_bastion_host.prod.id
}
