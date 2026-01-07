locals {
  subnets = {
    "public-1a"  = azurerm_subnet.subnet-public-1a.id
    "private-1a" = azurerm_subnet.subnet-private-1a.id
    "public-2a"  = azurerm_subnet.subnet-public-2a.id
    "private-2a" = azurerm_subnet.subnet-private-2a.id
  }
}

# Public IPs only for subnets with "public" in the key
resource "azurerm_public_ip" "vm_pip" {
  for_each            = { for k, v in local.subnets : k => v if contains([k], "public") }
  name                = "pip-${each.key}"
  location            = azurerm_resource_group.peering-rg.location
  resource_group_name = azurerm_resource_group.peering-rg.name
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_network_interface" "peering-nis" {
  for_each            = local.subnets
  name                = "peering-ni-${each.key}"
  location            = azurerm_resource_group.peering-rg.location
  resource_group_name = azurerm_resource_group.peering-rg.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = each.value
    private_ip_address_allocation = "Dynamic"

    # Attach public IP only if it exists
    public_ip_address_id = try(azurerm_public_ip.vm_pip[each.key].id, null)
  }
}

resource "azurerm_linux_virtual_machine" "vms" {
  for_each            = local.subnets
  name                = "vm-${each.key}"
  resource_group_name = azurerm_resource_group.peering-rg.name
  location            = azurerm_resource_group.peering-rg.location
  size                = "Standard_B2ats_v2"
  admin_username      = "ubuntu"

  network_interface_ids = [
    azurerm_network_interface.peering-nis[each.key].id
  ]

  user_data = base64encode(file("./userdata.sh"))

  admin_ssh_key {
    username   = "ubuntu"
    public_key = file("./.ssh/vnet-peering-key.pub")
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts"
    version   = "latest"
  }
}
