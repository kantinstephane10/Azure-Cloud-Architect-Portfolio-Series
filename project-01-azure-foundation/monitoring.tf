resource "azurerm_log_analytics_workspace" "prod" {
  name                = "law-contoso-prod"
  location            = azurerm_resource_group.prod.location
  resource_group_name = azurerm_resource_group.prod.name
  sku                 = "PerGB2018"
  retention_in_days   = 30

  tags = var.tags
}

resource "azurerm_monitor_action_group" "prod" {
  name                = "ag-contoso-prod"
  resource_group_name = azurerm_resource_group.prod.name
  short_name          = "contosoprod"

  email_receiver {
    name                    = "primary-oncall"
    email_address           = var.alert_email_address
    use_common_alert_schema = true
  }

  tags = var.tags
}
