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

variable "alert_email" {
  description = "Email address for alert notifications"
  type        = string
}

variable "retention_days" {
  description = "Log Analytics retention in days"
  type        = number
  default     = 30
}

variable "custom_alerts" {
  description = "Optional custom alert rules"
  type = list(object({
    name      = string
    query     = string
    threshold = number
    severity  = number
  }))
  default = []
}

module "naming" {
  source      = "../azure-naming"
  project     = var.project
  environment = var.environment
  location    = var.location
}

resource "azurerm_log_analytics_workspace" "this" {
  name                = module.naming.log_analytics
  location            = var.location
  resource_group_name = module.naming.resource_group
  sku                 = "PerGB2018"
  retention_in_days   = var.retention_days
}

resource "azurerm_application_insights" "this" {
  name                = module.naming.app_insights
  location            = var.location
  resource_group_name = module.naming.resource_group
  workspace_id        = azurerm_log_analytics_workspace.this.id
  application_type    = "web"
}

resource "azurerm_monitor_action_group" "this" {
  name                = "ag-${var.project}-${var.environment}"
  resource_group_name = module.naming.resource_group
  short_name          = substr(var.project, 0, 12)

  email_receiver {
    name          = "team"
    email_address = var.alert_email
  }
}

resource "azurerm_monitor_scheduled_query_rules_alert_v2" "custom" {
  for_each = { for idx, alert in var.custom_alerts : alert.name => alert }

  name                = each.value.name
  resource_group_name = module.naming.resource_group
  location            = var.location
  severity            = each.value.severity
  window_duration     = "PT5M"
  evaluation_frequency = "PT5M"

  scopes = [azurerm_application_insights.this.id]

  criteria {
    query            = each.value.query
    time_aggregation_method = "Count"
    operator         = "GreaterThan"
    threshold        = each.value.threshold
  }

  action {
    action_groups = [azurerm_monitor_action_group.this.id]
  }
}

output "log_analytics_workspace_id" {
  value = azurerm_log_analytics_workspace.this.id
}

output "app_insights_connection_string" {
  value     = azurerm_application_insights.this.connection_string
  sensitive = true
}

output "app_insights_instrumentation_key" {
  value     = azurerm_application_insights.this.instrumentation_key
  sensitive = true
}
