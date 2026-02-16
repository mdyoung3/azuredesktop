# Azure Virtual Desktop Environment

An Infrastructure as Code (IaC) project using Terraform to provision a Windows 11 virtual desktop in Microsoft Azure with RDP access. This project demonstrates secure cloud infrastructure practices aligned with NIST 800-171 control families, with an emphasis on access control, network segmentation, and compliance-ready resource governance.

## Architecture Overview

This configuration deploys the following resources within a single Azure resource group:

- **Virtual Network** with a `10.0.0.0/16` address space, providing network isolation for all compute resources
- **Subnet** (`10.0.2.0/24`) for internal workloads, segmented from the broader VNet
- **Network Security Group (NSG)** restricting inbound RDP (port 3389) to a single whitelisted IP address, associated at the subnet level
- **Windows Virtual Machine** (Windows 11 Pro 23H2) using password-based authentication with credentials stored in Azure Key Vault
- **Public IP** for remote administration, scoped behind NSG rules
- **Network Interface** bridging the VM to the internal subnet with the public IP attached
- **Azure Key Vault** for secure storage of the VM admin password

### Network Diagram

```
┌─────────────────────────────────────────────────────┐
│  Azure Resource Group                               │
│                                                     │
│  ┌───────────────────────────────────────────────┐  │
│  │  Virtual Network (10.0.0.0/16)                │  │
│  │                                               │  │
│  │  ┌─────────────────────────────────────────┐  │  │
│  │  │  Subnet: internal (10.0.2.0/24)         │  │  │
│  │  │  ┌──────────┐    ┌───────────────────┐  │  │  │
│  │  │  │   NSG    │───▶│  Network Interface │  │  │  │
│  │  │  │ RDP only │    │  ┌─────────────┐  │  │  │  │
│  │  │  │ (1 IP)   │    │  │ Windows VM  │  │  │  │  │
│  │  │  └──────────┘    │  │ Win 11 Pro  │  │  │  │  │
│  │  │                  │  └─────────────┘  │  │  │  │
│  │  │                  └───────────────────┘  │  │  │
│  │  └──────────────────────────┬──────────────┘  │  │
│  │                             │                 │  │
│  └─────────────────────────────┼─────────────────┘  │
│                                │                    │
│                       ┌────────┴────────┐           │
│                       │   Public IP     │           │
│                       │   (Static)      │           │
│                       └─────────────────┘           │
└─────────────────────────────────────────────────────┘
```

## Security Considerations

This project applies several security practices relevant to regulated and compliance-driven environments:

### Access Control (NIST 800-171: AC-17 — Remote Access)

- RDP is the sole remote access method, restricted to a single whitelisted IP address via NSG rules
- All other inbound traffic is denied by default via Azure NSG implicit deny rules

### Network Segmentation (NIST 800-171: SC-7 — Boundary Protection)

- Workloads are isolated within a dedicated VNet and subnet
- The NSG is associated at the subnet level, enforcing consistent security policy across all resources within the subnet rather than per-NIC, which reduces configuration drift

### Authentication (NIST 800-171: IA-2 — Identification and Authentication)

- Admin credentials are stored in Azure Key Vault rather than in plaintext configuration
- Admin access is limited to a single named account

### Resource Governance

All resources are tagged with compliance metadata to support automated policy enforcement and audit readiness:

| Tag                    | Purpose                                                                 |
|------------------------|-------------------------------------------------------------------------|
| `environment`          | Identifies the deployment stage (dev, staging, prod)                    |
| `project`              | Groups resources by project for cost tracking and ownership             |
| `data_classification`  | Enables Azure Policy rules based on data sensitivity (e.g., CUI, public)|
| `compliance_framework` | Maps resources to applicable regulatory frameworks (e.g., NIST-800-171) |
| `managed_by`           | Indicates the provisioning method for change control audits             |
| `owner`                | Identifies the responsible party for incident response                  |

## Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/install) >= 1.0 (or [OpenTofu](https://opentofu.org/))
- [Azure CLI](https://learn.microsoft.com/en-us/cli/azure/install-azure-cli) authenticated (`az login`)
- An Azure subscription with an active resource provider for `Microsoft.Compute`

## Usage

1. **Clone the repository:**

   ```bash
   git clone git@github.com:mdyoung3/azure_virtual_desktop.git
   cd azure_virtual_desktop
   ```

2. **Create your variable overrides:**

   Edit `terraform.tfvars` with your values:

   ```hcl
   project_name   = "azure_virtual_desktop"
   vm_name        = "my-windows-vm"
   ip_address     = "YOUR_PUBLIC_IP"
   admin_password = "YourSecurePassword123!"
   ```

3. **Initialize and plan:**

   ```bash
   terraform init
   terraform plan
   ```

4. **Apply:**

   ```bash
   terraform apply
   ```

5. **Connect to the VM via RDP:**

   ```bash
   # Get the public IP
   terraform output public_ip

   # Connect using the RDP command (Windows)
   mstsc /v:$(terraform output -raw public_ip)

   # Or on macOS, open Microsoft Remote Desktop and add the IP
   # Username: adminuser
   # Password: (the admin_password you configured)
   ```

6. **Tear down when finished:**

   ```bash
   terraform destroy
   ```

## Technologies

- **Terraform** — Infrastructure as Code
- **Microsoft Azure** — Cloud platform (Resource Groups, VNets, NSGs, Windows VMs, Key Vault)
- **Windows 11 Pro** — Desktop operating system
