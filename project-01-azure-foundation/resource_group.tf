resource "azurerm_resource_group" "prod" {
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}
