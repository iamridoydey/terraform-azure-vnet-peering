# Resource group
resource "azurerm_resource_group" "peering-rg" {
  name     = "${var.app_name}-rg"
  location = "Korea Central"
}

#######################################################################
########################    VNET-1 BLOCK   ############################
#######################################################################

resource "azurerm_virtual_network" "vnet-1" {
  name                = "vnet-1"
  resource_group_name = azurerm_resource_group.peering-rg.name
  address_space       = ["10.0.0.0/16"]
  location            = azurerm_resource_group.peering-rg.location
}

resource "azurerm_subnet" "subnet-public-1a" {
  name                 = "subnet-public-1a"
  resource_group_name  = azurerm_resource_group.peering-rg.name
  virtual_network_name = azurerm_virtual_network.vnet-1.name
  address_prefixes     = ["10.0.1.0/24"]
}

resource "azurerm_subnet" "subnet-private-1a" {
  name                 = "subnet-private-1a"
  resource_group_name  = azurerm_resource_group.peering-rg.name
  virtual_network_name = azurerm_virtual_network.vnet-1.name
  address_prefixes     = ["10.0.2.0/24"]
}

resource "azurerm_route_table" "rt-1" {
  name                = "rt-1"
  location            = azurerm_resource_group.peering-rg.location
  resource_group_name = azurerm_resource_group.peering-rg.name
}

resource "azurerm_subnet_route_table_association" "rt-1-public-association" {
  subnet_id      = azurerm_subnet.subnet-public-1a.id
  route_table_id = azurerm_route_table.rt-1.id
}

resource "azurerm_subnet_route_table_association" "rt-1-private-association" {
  subnet_id      = azurerm_subnet.subnet-private-1a.id
  route_table_id = azurerm_route_table.rt-1.id
}

#######################################################################
########################    VNET-2 BLOCK   ############################
#######################################################################

resource "azurerm_virtual_network" "vnet-2" {
  name                = "vnet-2"
  resource_group_name = azurerm_resource_group.peering-rg.name
  address_space       = ["12.0.0.0/16"]
  location            = azurerm_resource_group.peering-rg.location
}

resource "azurerm_subnet" "subnet-public-2a" {
  name                 = "subnet-public-2a"
  resource_group_name  = azurerm_resource_group.peering-rg.name
  virtual_network_name = azurerm_virtual_network.vnet-2.name
  address_prefixes     = ["12.0.1.0/24"]
}

resource "azurerm_subnet" "subnet-private-2a" {
  name                 = "subnet-private-2a"
  resource_group_name  = azurerm_resource_group.peering-rg.name
  virtual_network_name = azurerm_virtual_network.vnet-2.name
  address_prefixes     = ["12.0.2.0/24"]
}

resource "azurerm_route_table" "rt-2" {
  name                = "rt-2"
  location            = azurerm_resource_group.peering-rg.location
  resource_group_name = azurerm_resource_group.peering-rg.name
}

resource "azurerm_subnet_route_table_association" "rt-2-public-association" {
  subnet_id      = azurerm_subnet.subnet-public-2a.id
  route_table_id = azurerm_route_table.rt-2.id
}

resource "azurerm_subnet_route_table_association" "rt-2-private-association" {
  subnet_id      = azurerm_subnet.subnet-private-2a.id
  route_table_id = azurerm_route_table.rt-2.id
}

#######################################################################
#################   VNET-1 & VNET-2 SHARED BLOCK   ####################
#######################################################################

resource "azurerm_network_security_group" "peering-nsg" {
  name                = "${var.app_name}-nsg"
  location            = azurerm_resource_group.peering-rg.location
  resource_group_name = azurerm_resource_group.peering-rg.name

  dynamic "security_rule" {
    for_each = var.security_rules
    content {
      name                       = security_rule.value.name
      priority                   = security_rule.value.priority
      direction                  = security_rule.value.direction
      access                     = security_rule.value.access
      protocol                   = security_rule.value.protocol
      source_port_range          = security_rule.value.source_port_range
      destination_port_range     = security_rule.value.destination_port_range
      source_address_prefix      = "*"
      destination_address_prefix = "*"
    }
  }
}

resource "azurerm_subnet_network_security_group_association" "peering-nsg-association" {
  for_each = {
    "public-1a"  = azurerm_subnet.subnet-public-1a.id
    "private-1a" = azurerm_subnet.subnet-private-1a.id
    "public-2a"  = azurerm_subnet.subnet-public-2a.id
    "private-2a" = azurerm_subnet.subnet-private-2a.id
  }

  subnet_id                 = each.value
  network_security_group_id = azurerm_network_security_group.peering-nsg.id
}


# Peering
resource "azurerm_virtual_network_peering" "peer1to2" {
  name                      = "peer1to2"
  resource_group_name       = azurerm_resource_group.peering-rg.name
  virtual_network_name      = azurerm_virtual_network.vnet-1.name
  remote_virtual_network_id = azurerm_virtual_network.vnet-2.id
}

resource "azurerm_virtual_network_peering" "peer2to1" {
  name                      = "peer2to1"
  resource_group_name       = azurerm_resource_group.peering-rg.name
  virtual_network_name      = azurerm_virtual_network.vnet-2.name
  remote_virtual_network_id = azurerm_virtual_network.vnet-1.id
}