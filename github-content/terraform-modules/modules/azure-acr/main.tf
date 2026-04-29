variable "project" {
  description = "Project or service name"
  type        = string
}

variable "environment" {
  description = "Deployment environment"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
  default     = "uksouth"
}

variable "sku" {
  description = "ACR SKU"
  type        = string
  default     = "Basic"

  validation {
    condition     = contains(["Basic", "Standard", "Premium"], var.sku)
    error_message = "SKU must be Basic, Standard, or Premium."
  }
}

module "naming" {
  source      = "../azure-naming"
  project     = var.project
  environment = var.environment
  location    = var.location
}

resource "azurerm_container_registry" "this" {
  name                = module.naming.container_registry
  resource_group_name = module.naming.resource_group
  location            = var.location
  sku                 = var.sku
  admin_enabled       = false

  dynamic "retention_policy" {
    for_each = var.sku == "Premium" ? [1] : []
    content {
      enabled = true
      days    = 30
    }
  }
}

output "acr_login_server" {
  value = azurerm_container_registry.this.login_server
}

output "acr_id" {
  value = azurerm_container_registry.this.id
}
