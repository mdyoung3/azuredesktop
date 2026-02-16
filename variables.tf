variable "location" {
  type    = string
  default = "westus3"
}

variable "project_name" {
  type = string
}

variable "environment" {
  type    = string
  default = "test"
}

variable "vm_name" {
  type        = string
  description = "The name of the Windows virtual machine."
}

variable "ip_address" {
  type        = string
  description = "Local ip address"
}

variable "virtual_machine_size" {
  type        = string
  description = "Size of the virtual machine"
  default     = "Standard_D2s_v3"
}

variable "admin_password" {
  type        = string
  description = "Admin password for the Windows virtual machine"
  sensitive   = true
}

variable "common_tags" {
  type = map(string)
  default = {
    environment          = "dev"
    project              = "azure-virtual-desktop"
    data_classification  = "cui"
    compliance_framework = "NIST-800-171"
    managed_by           = "terraform"
    owner                = "marco"
  }
}
