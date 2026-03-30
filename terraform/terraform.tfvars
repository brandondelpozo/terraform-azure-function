# Terraform Variables File
# Customize these values for your deployment

location           = "canadacentral"
environment        = "dev"
project_name       = "funcapp"
function_app_name  = ""  # Leave empty to auto-generate
storage_account_name = ""  # Leave empty to auto-generate
app_service_plan_name = ""  # Leave empty to auto-generate

tags = {
  Terraform   = "true"
  Environment = "dev"
  Project     = "AzureFunctions"
}
