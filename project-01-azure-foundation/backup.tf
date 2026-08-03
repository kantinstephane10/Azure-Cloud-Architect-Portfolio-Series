resource "azurerm_recovery_services_vault" "prod" {
  name                = "rsv-contoso-prod"
  location            = azurerm_resource_group.prod.location
  resource_group_name = azurerm_resource_group.prod.name
  sku                 = "Standard"
  soft_delete_enabled = true

  tags = var.tags
}
