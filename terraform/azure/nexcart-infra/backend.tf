terraform {
  backend "azurerm" {
    resource_group_name  = "rg-nexcart-tfstate"
    storage_account_name = "stnexcarttfstate"
    container_name       = "tfstate"
    key                  = "nexcart.tfstate"
  }
}