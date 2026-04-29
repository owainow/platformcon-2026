variable "project" {
  description = "Project or service name"
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,20}$", var.project))
    error_message = "Project name must be lowercase alphanumeric with hyphens, 2-21 chars."
  }
}

variable "environment" {
  description = "Deployment environment"
  type        = string

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be one of: dev, staging, prod."
  }
}

variable "location" {
  description = "Azure region"
  type        = string
  default     = "uksouth"
}

locals {
  base   = "${var.project}-${var.environment}"
  prefix = "${var.project}-${var.environment}"
}

output "resource_group" {
  value = "rg-${local.base}"
}

output "container_app" {
  value = local.base
}

output "container_app_environment" {
  value = "cae-${local.base}"
}

output "log_analytics" {
  value = "log-${local.base}"
}

output "app_insights" {
  value = "ai-${local.base}"
}

output "key_vault" {
  value = "kv-${replace(local.base, "-", "")}"
}

output "container_registry" {
  value = "cr${replace(local.base, "-", "")}"
}

output "storage_account" {
  value = "st${replace(local.base, "-", "")}"
}
