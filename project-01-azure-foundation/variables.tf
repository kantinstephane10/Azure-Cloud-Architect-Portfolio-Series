variable "location" {
  description = "Azure region for all resources."
  type        = string
  default     = "Central US"
}

variable "resource_group_name" {
  description = "Name of the resource group."
  type        = string
  default     = "rg-contoso-prod"
}

variable "vnet_name" {
  description = "Name of the virtual network."
  type        = string
  default     = "vnet-contoso-prod"
}

variable "vnet_address_space" {
  description = "Address space for the virtual network."
  type        = list(string)
  default     = ["10.10.0.0/16"]
}

variable "subnets" {
  description = "Subnet name to CIDR map. GatewaySubnet and AzureBastionSubnet are Azure-reserved names required by their respective services."
  type        = map(string)
  default = {
    GatewaySubnet            = "10.10.0.0/27"
    AzureBastionSubnet       = "10.10.0.32/26"
    ApplicationGatewaySubnet = "10.10.1.0/24"
    WebSubnet                = "10.10.2.0/24"
    AppSubnet                = "10.10.3.0/24"
    DatabaseSubnet           = "10.10.4.0/24"
    ManagementSubnet         = "10.10.5.0/24"
  }
}

variable "app_port" {
  description = "TCP port the application tier listens on."
  type        = number
  default     = 8080
}

variable "sql_port" {
  description = "TCP port the database tier listens on."
  type        = number
  default     = 1433
}

variable "storage_account_name" {
  description = "Globally unique name for the storage account (lowercase letters/numbers only, 3-24 chars)."
  type        = string
  default     = "stcontosoprod001"

  validation {
    condition     = can(regex("^[a-z0-9]{3,24}$", var.storage_account_name))
    error_message = "storage_account_name must be 3-24 lowercase letters/numbers only."
  }
}

variable "alert_email_address" {
  description = "Email address to receive Azure Monitor alerts. Supply via terraform.tfvars (not committed)."
  type        = string
}

variable "tags" {
  description = "Common tags applied to all resources."
  type        = map(string)
  default = {
    project     = "azure-foundation"
    environment = "prod"
    customer    = "contoso"
    managed_by  = "terraform"
  }
}
