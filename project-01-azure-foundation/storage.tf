resource "azurerm_storage_account" "prod" {
  name                = var.storage_account_name
  resource_group_name = azurerm_resource_group.prod.name
  location            = azurerm_resource_group.prod.location

  account_tier              = "Standard"
  account_replication_type  = "LRS"
  min_tls_version           = "TLS1_2"
  enable_https_traffic_only = true

  tags = var.tags
}
