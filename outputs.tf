output "public_ip" {
  value = azurerm_public_ip.external.ip_address
}

output "rdp_connection" {
  value = "mstsc /v:${azurerm_public_ip.external.ip_address}"
}
