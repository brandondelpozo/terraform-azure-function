# Azure Functions with Terraform IaC

This project demonstrates an Azure Functions application with infrastructure-as-code using **Terraform**.

## Project Structure

```
azure-functions-terraform/
├── MyFunctionApp/                 # Azure Functions application
│   ├── function_app.py           # Python function definitions
│   ├── requirements.txt           # Python dependencies
│   ├── host.json                 # Functions configuration
│   └── local.settings.json        # Local development settings
└── terraform/                     # Terraform IaC files
    ├── provider.tf               # Azure provider configuration
    ├── main.tf                   # Infrastructure definitions
    ├── variables.tf              # Input variables
    ├── outputs.tf                # Output values
    └── terraform.tfvars          # Variable values
```

## What's Included

### Azure Functions (MyFunctionApp/)
- **HttpTrigger**: HTTP endpoint that returns a personalized greeting
- **ProcessMessage**: Queue-triggered function for processing messages from Azure Storage Queue

### Infrastructure (terraform/)
Terraform configuration that provisions:
- **Resource Group**: Container for all Azure resources
- **Storage Account**: Blob storage and message queues
- **Storage Queue**: Message queue for async processing
- **Storage Share**: File share for Functions runtime
- **App Service Plan**: Consumption plan for Functions (pay-per-execution)
- **Function App**: Serverless compute environment
- **Application Insights**: Logging and monitoring

## Key Azure Services

| Resource | Purpose |
|----------|---------|
| Function App | Serverless compute - runs your Python functions |
| Storage Account | Storage for queue messages and function data |
| Storage Queue | Message queue for async processing |
| App Insights | Monitoring, logging, and diagnostics |
| Service Plan | Manages compute resources for Functions |

## Terraform Benefits

- **Declarative Configuration**: Define infrastructure as code
- **State Management**: Terraform tracks state for idempotent deployments
- **Multi-Cloud**: Can be adapted for AWS, GCP, etc.
- **Modularity**: Easy to create reusable modules
- **Lifecycle Management**: Create, update, and destroy infrastructure easily

## Prerequisites

- [Terraform](https://www.terraform.io/downloads.html) >= 1.0
- [Azure CLI](https://docs.microsoft.com/cli/azure/install-azure-cli)
- An Azure subscription

## Deployment

### Step 1: Authenticate with Azure

```bash
az login
```

### Step 2: Initialize Terraform

```bash
cd terraform
terraform init
```

### Step 3: Plan Deployment

```bash
terraform plan -out=tfplan
```

### Step 4: Apply Configuration

```bash
terraform apply tfplan
```

### View Outputs

```bash
terraform output
# Get sensitive values:
terraform output -raw application_insights_connection_string
terraform output -raw storage_account_primary_connection_string
```

## Local Development

```bash
# Install Python dependencies
cd MyFunctionApp
pip install -r requirements.txt

# Run locally
func start
```

## Useful Terraform Commands

```bash
# Check what will change
terraform plan

# Apply changes
terraform apply

# Destroy all resources
terraform destroy

# View current state
terraform show

# Refresh state from Azure
terraform refresh

# Import existing resources
terraform import azurerm_storage_account.sa /subscriptions/.../providers/Microsoft.Storage/storageAccounts/mystorageaccount
```

## Environment Management

To manage multiple environments (dev, staging, prod), use separate `.tfvars` files:

```bash
# Deploy to dev
terraform apply -var-file="terraform.dev.tfvars"

# Deploy to prod
terraform apply -var-file="terraform.prod.tfvars"
```

Create `terraform.dev.tfvars`:
```hcl
environment = "dev"
location    = "eastus"
```

Create `terraform.prod.tfvars`:
```hcl
environment = "prod"
location    = "westus"
```

## State Management

### Local State (Development)
Default - stored in `terraform.tfstate` locally

### Remote State (Recommended for Teams)
Store state in Azure Blob Storage:

```hcl
# backend.tf
terraform {
  backend "azurerm" {
    resource_group_name  = "my-rg"
    storage_account_name = "mystorageaccount"
    container_name       = "tfstate"
    key                  = "prod.tfstate"
  }
}
```

Then run:
```bash
terraform init
```

## Variables

Edit `terraform.tfvars` to customize:

| Variable | Default | Description |
|----------|---------|-------------|
| `location` | eastus | Azure region |
| `environment` | dev | Environment name |
| `project_name` | funcapp | Project prefix |
| `function_app_name` | "" | Custom Function App name (auto-generated if empty) |
| `storage_account_name` | "" | Custom Storage Account name (auto-generated if empty) |

## Comparison: Bicep vs Terraform

| Feature | Bicep | Terraform |
|---------|-------|-----------|
| **Language** | Azure-specific DSL | HCL (multi-cloud) |
| **Learning Curve** | Easier for Azure | Steeper but universal |
| **State Management** | ARM templates | Terraform state files |
| **Modularity** | Good | Excellent |
| **Ecosystem** | Azure-focused | Broad ecosystem |

## Next Steps

- Create modules for reusability (`modules/function_app`, `modules/storage`)
- Set up automated testing with Terraform
- Integrate with CI/CD pipelines (GitHub Actions, Azure DevOps)
- Add more resources (Cosmos DB, Event Hub, Service Bus, etc.)
- Implement remote state management for team collaboration
