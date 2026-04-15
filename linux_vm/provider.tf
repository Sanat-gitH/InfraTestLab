terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "4.67.0"
    }
  }
  backend "azurerm" {
    resource_group_name =  "myRg245" # Can also be set via ARM_ACCESS_KEY environment variable.
    storage_account_name = "duappstg340"                                 # Can be passed via -backend-config="storage_account_name=<storage account name>"` in the init command.
    container_name       = "containerdu358"                                  # Can be passed via -backend-config="container_name=<container name>"` in the init command.
    key                  = "terraform.tfstate"                   # Can be passed via -backend-config="key=<blob key name>"` in the init command.
  }
}

provider "azurerm" {
features {}
subscription_id = "2200de87-5e97-4442-8c79-31f27e66b824"
}
