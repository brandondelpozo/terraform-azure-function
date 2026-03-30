locals {
  function_app_name     = var.function_app_name != "" ? var.function_app_name : "${var.project_name}-${var.environment}-${random_string.resource_suffix.result}"
  storage_account_name  = var.storage_account_name != "" ? var.storage_account_name : "sa${replace(var.project_name, "-", "")}${substr(var.environment, 0, 1)}${random_integer.storage_suffix.result}"
  app_service_plan_name = var.app_service_plan_name != "" ? var.app_service_plan_name : "${var.project_name}-plan-${var.environment}"
}

# Random string for unique naming
resource "random_string" "resource_suffix" {
  length  = 8
  special = false
  lower   = true
  override_special = ""
}

resource "random_integer" "storage_suffix" {
  min = 1000
  max = 9999
}

# Resource Group
data "azurerm_client_config" "current" {}

resource "azurerm_resource_group" "rg" {
  name     = "${var.project_name}-rg-${var.environment}"
  location = var.location
  tags     = var.tags
}

# Storage Account
resource "azurerm_storage_account" "sa" {
  name                     = local.storage_account_name
  resource_group_name      = azurerm_resource_group.rg.name
  location                 = azurerm_resource_group.rg.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
  https_traffic_only_enabled = true
  
  tags = var.tags

  depends_on = [azurerm_resource_group.rg]
}

# Storage Queue
resource "azurerm_storage_queue" "queue" {
  name                 = "myqueue"
  storage_account_name = azurerm_storage_account.sa.name

  depends_on = [azurerm_storage_account.sa]
}

# App Service Plan (Consumption tier for Functions)
resource "azurerm_service_plan" "asp" {
  name                = local.app_service_plan_name
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  os_type             = "Linux"
  sku_name            = "Y1"

  tags = var.tags

  depends_on = [azurerm_resource_group.rg]
}

# Application Insights
resource "azurerm_application_insights" "appinsights" {
  name                = "${var.project_name}-appinsights-${var.environment}"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  application_type    = "web"
  workspace_id        = "/subscriptions/22109732-7f59-4d79-9e8d-287973f3802e/resourceGroups/ai_funcapp-appinsights-dev_8fd9fbc9-4759-4e5a-9abf-79c177f5a560_managed/providers/Microsoft.OperationalInsights/workspaces/managed-funcapp-appinsights-dev-ws"

  tags = var.tags

  depends_on = [azurerm_resource_group.rg]
}

# Function App
resource "azurerm_linux_function_app" "funcapp" {
  name                = local.function_app_name
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  service_plan_id     = azurerm_service_plan.asp.id

  storage_account_name       = azurerm_storage_account.sa.name
  storage_account_access_key = azurerm_storage_account.sa.primary_access_key

  site_config {
    application_stack {
      python_version = "3.11"
    }
    
    application_insights_connection_string = azurerm_application_insights.appinsights.connection_string
  }

  app_settings = {
    "FUNCTIONS_WORKER_RUNTIME"             = "python"
    "FUNCTIONS_EXTENSION_VERSION"          = "~4"
    "WEBSITE_CONTENTAZUREFILECONNECTIONSTRING" = "DefaultEndpointsProtocol=https;AccountName=${azurerm_storage_account.sa.name};EndpointSuffix=core.windows.net;AccountKey=${azurerm_storage_account.sa.primary_access_key}"
    "WEBSITE_CONTENTSHARE"                 = lower(local.function_app_name)
    "APPLICATIONINSIGHTS_CONNECTION_STRING" = azurerm_application_insights.appinsights.connection_string
    "ApplicationInsightsAgent_EXTENSION_VERSION" = "~3"
  }

  https_only = true

  identity {
    type = "SystemAssigned"
  }

  tags = var.tags

  depends_on = [
    azurerm_service_plan.asp,
    azurerm_storage_account.sa,
    azurerm_application_insights.appinsights
  ]
}

# Storage Account File Share for Functions
resource "azurerm_storage_share" "share" {
  name                 = lower(local.function_app_name)
  storage_account_name = azurerm_storage_account.sa.name
  quota                = 5120

  depends_on = [azurerm_storage_account.sa]
}
