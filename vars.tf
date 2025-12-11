variable "subscription_id" {
    description = "The subscription ID for the Azure account."
    type        = string
}

variable "tenant_id"  {
    description = "The tenant ID for the Azure service principal."
    type        = string
}

variable "client_id" {
    description = "The client ID for the Azure service principal."
    type        = string
}

variable "client_secret" {
  description = "The client secret for the Azure service principal."
  type        = string
  sensitive   = true
}

variable "admin_pass" {
    description = "Admin password for the virtual machine."
    type        = string
    sensitive   = true
}




