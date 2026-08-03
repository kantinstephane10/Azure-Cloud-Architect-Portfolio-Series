# Project 1 — Azure Foundation for a Small Business

Terraform implementation of the manual foundation build-out: resource group, hub
virtual network, subnetting, NSGs, storage, backup vault, monitoring, and
Bastion — for a fictional customer, Contoso.

## What this deploys

| Resource | Name | Notes |
|---|---|---|
| Resource Group | `rg-contoso-prod` | Central US |
| Virtual Network | `vnet-contoso-prod` | `10.10.0.0/16` |
| Subnets | `GatewaySubnet`, `AzureBastionSubnet`, `ApplicationGatewaySubnet`, `WebSubnet`, `AppSubnet`, `DatabaseSubnet`, `ManagementSubnet` | `GatewaySubnet` / `AzureBastionSubnet` are Azure-reserved names |
| NSGs | `nsg-web`, `nsg-app`, `nsg-db`, `nsg-mgmt` | see rules below |
| Storage Account | `stcontosoprod001` | Standard LRS, HTTPS-only, TLS 1.2 minimum |
| Recovery Services Vault | `rsv-contoso-prod` | Standard SKU |
| Log Analytics Workspace | `law-contoso-prod` | PerGB2018, 30-day retention |
| Monitor Action Group | `ag-contoso-prod` | Single email receiver |
| Azure Bastion | `bastion-contoso` | Basic SKU, new Standard public IP |

`ApplicationGatewaySubnet` and `GatewaySubnet` are provisioned empty in this
phase — they exist so a later phase can drop in Application Gateway / VPN
Gateway without re-cutting the address space.

## NSG rule design

- **nsg-web** — inbound 80/443 allowed only from `ApplicationGatewaySubnet`.
  Nothing reaches the web tier directly from the internet.
- **nsg-app** — inbound `var.app_port` (default `8080`) allowed only from
  `WebSubnet`.
- **nsg-db** — inbound `var.sql_port` (default `1433`) allowed only from
  `AppSubnet`, plus an explicit outbound deny to the `Internet` service tag
  (overrides Azure's default allow-outbound rule — the data tier should never
  need to reach the public internet).
- **nsg-mgmt** — inbound SSH (22) and RDP (3389) allowed only from
  `AzureBastionSubnet`, so operators can only reach management targets through
  Bastion.

`AzureBastionSubnet` itself is intentionally left without a custom NSG in this
module — Azure enforces its own required rules on that subnet, and attaching
one incorrectly is a common way to break Bastion connectivity.

## Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/downloads) >= 1.7
- [Azure CLI](https://learn.microsoft.com/cli/azure/install-azure-cli), logged
  in and pointed at the target subscription:

  ```bash
  az login
  az account set --subscription "<subscription-id-or-name>"
  ```

## Usage

```bash
cp terraform.tfvars.example terraform.tfvars
# edit terraform.tfvars — at minimum set alert_email_address

terraform init
terraform fmt -check
terraform validate
terraform plan -out tfplan
terraform apply tfplan
```

`terraform.tfvars` is git-ignored — it's where the real alert email and any
overrides (subscription-specific storage account name, etc.) live. Only
`terraform.tfvars.example` is committed.

## State

This module uses local state, which is fine for a portfolio/demo run but not
for a real customer engagement. For production, configure a remote backend
(an Azure Storage Account container) in `versions.tf`:

```hcl
terraform {
  backend "azurerm" {
    resource_group_name  = "rg-tfstate"
    storage_account_name = "sttfstateunique"
    container_name       = "tfstate"
    key                  = "contoso-prod-foundation.tfstate"
  }
}
```

## Tearing down

```bash
terraform destroy
```

Recovery Services vaults refuse deletion while they still hold backup items or
have soft-delete-protected data; if `destroy` fails on `rsv-contoso-prod`,
disable soft delete / remove protected items in the portal first.
