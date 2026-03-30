variable "location" {
  description = "Azure region for resources"
  type        = string
  default     = "eastus"
}

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
  default     = "dev"
}

variable "project_name" {
  description = "Project name prefix for resource naming"
  type        = string
  default     = "funcapp"
}

variable "function_app_name" {
  description = "Name of the Function App"
  type        = string
  default     = ""
}

variable "storage_account_name" {
  description = "Name of the Storage Account"
  type        = string
  default     = ""
}

variable "app_service_plan_name" {
  description = "Name of the App Service Plan"
  type        = string
  default     = ""
}

variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
  default = {
    Terraform   = "true"
    Environment = "dev"
  }
}
