# nsg-web: allows inbound HTTP/HTTPS from the Application Gateway subnet only.
resource "azurerm_network_security_group" "web" {
  name                = "nsg-web"
  location            = azurerm_resource_group.prod.location
  resource_group_name = azurerm_resource_group.prod.name
  tags                = var.tags

  security_rule {
    name                       = "Allow-AppGw-HTTP"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "80"
    source_address_prefix      = var.subnets["ApplicationGatewaySubnet"]
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "Allow-AppGw-HTTPS"
    priority                   = 110
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "443"
    source_address_prefix      = var.subnets["ApplicationGatewaySubnet"]
    destination_address_prefix = "*"
  }
}

# nsg-app: allows inbound app-port traffic from the web subnet only.
resource "azurerm_network_security_group" "app" {
  name                = "nsg-app"
  location            = azurerm_resource_group.prod.location
  resource_group_name = azurerm_resource_group.prod.name
  tags                = var.tags

  security_rule {
    name                       = "Allow-Web-AppPort"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = tostring(var.app_port)
    source_address_prefix      = var.subnets["WebSubnet"]
    destination_address_prefix = "*"
  }
}

# nsg-db: allows inbound SQL traffic from the app subnet only, and explicitly
# blocks outbound Internet access (overrides the default allow-Internet rule).
resource "azurerm_network_security_group" "db" {
  name                = "nsg-db"
  location            = azurerm_resource_group.prod.location
  resource_group_name = azurerm_resource_group.prod.name
  tags                = var.tags

  security_rule {
    name                       = "Allow-App-SQL"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = tostring(var.sql_port)
    source_address_prefix      = var.subnets["AppSubnet"]
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "Deny-Internet-Outbound"
    priority                   = 200
    direction                  = "Outbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "*"
    destination_address_prefix = "Internet"
  }
}

# nsg-mgmt: allows inbound SSH/RDP from the Azure Bastion subnet only.
resource "azurerm_network_security_group" "mgmt" {
  name                = "nsg-mgmt"
  location            = azurerm_resource_group.prod.location
  resource_group_name = azurerm_resource_group.prod.name
  tags                = var.tags

  security_rule {
    name                       = "Allow-Bastion-SSH"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = var.subnets["AzureBastionSubnet"]
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "Allow-Bastion-RDP"
    priority                   = 110
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "3389"
    source_address_prefix      = var.subnets["AzureBastionSubnet"]
    destination_address_prefix = "*"
  }
}

resource "azurerm_subnet_network_security_group_association" "web" {
  subnet_id                 = azurerm_subnet.this["WebSubnet"].id
  network_security_group_id = azurerm_network_security_group.web.id
}

resource "azurerm_subnet_network_security_group_association" "app" {
  subnet_id                 = azurerm_subnet.this["AppSubnet"].id
  network_security_group_id = azurerm_network_security_group.app.id
}

resource "azurerm_subnet_network_security_group_association" "db" {
  subnet_id                 = azurerm_subnet.this["DatabaseSubnet"].id
  network_security_group_id = azurerm_network_security_group.db.id
}

resource "azurerm_subnet_network_security_group_association" "mgmt" {
  subnet_id                 = azurerm_subnet.this["ManagementSubnet"].id
  network_security_group_id = azurerm_network_security_group.mgmt.id
}
