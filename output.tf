output "vm_ip_addresses" {
  value = {
    for k, vm in azurerm_linux_virtual_machine.vms :
    k => {
      private_ip = azurerm_network_interface.peering-nis[k].ip_configuration[0].private_ip_address
      public_ip  = try(azurerm_public_ip.vm_pip[k].ip_address, null)
    }
  }
}
