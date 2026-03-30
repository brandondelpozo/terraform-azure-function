output "resource_group_name" {
  description = "Name of the resource group"
  value       = azurerm_resource_group.rg.name
}

output "resource_group_id" {
  description = "ID of the resource group"
  value       = azurerm_resource_group.rg.id
}

output "function_app_id" {
  description = "ID of the Function App"
  value       = azurerm_linux_function_app.funcapp.id
}

output "function_app_name" {
  description = "Name of the Function App"
  value       = azurerm_linux_function_app.funcapp.name
}

output "function_app_url" {
  description = "URL of the Function App"
  value       = "https://${azurerm_linux_function_app.funcapp.default_hostname}"
}

output "function_app_identity" {
  description = "Service Principal ID of the Function App"
  value       = azurerm_linux_function_app.funcapp.identity[0].principal_id
}

output "storage_account_id" {
  description = "ID of the Storage Account"
  value       = azurerm_storage_account.sa.id
}

output "storage_account_name" {
  description = "Name of the Storage Account"
  value       = azurerm_storage_account.sa.name
}

output "storage_account_primary_connection_string" {
  description = "Primary connection string for the Storage Account"
  value       = azurerm_storage_account.sa.primary_connection_string
  sensitive   = true
}

output "application_insights_key" {
  description = "Instrumentation Key of Application Insights"
  value       = azurerm_application_insights.appinsights.instrumentation_key
  sensitive   = true
}

output "application_insights_connection_string" {
  description = "Connection string of Application Insights"
  value       = azurerm_application_insights.appinsights.connection_string
  sensitive   = true
}

output "service_plan_id" {
  description = "ID of the App Service Plan"
  value       = azurerm_service_plan.asp.id
}
