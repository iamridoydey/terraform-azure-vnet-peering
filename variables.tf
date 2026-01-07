variable "app_name" {
  description = "App name"
  type        = string
  default     = "peering"
}


variable "security_rules" {
  description = "Security group rules"
  type = list(object(
    {
      name                   = string
      priority               = number
      direction              = string
      access                 = string
      protocol               = string
      source_port_range      = string
      destination_port_range = string
    }
  ))

  default = [
    {
      name                   = "AllowHttp"
      priority               = 100
      direction              = "Inbound"
      access                 = "Allow"
      protocol               = "Tcp"
      source_port_range      = "*"
      destination_port_range = "80"
    },
    {
      name                   = "AllowHttps"
      priority               = 101
      direction              = "Inbound"
      access                 = "Allow"
      protocol               = "Tcp"
      source_port_range      = "*"
      destination_port_range = "443"
    },
    {
      name                   = "AllowSsh"
      priority               = 102
      direction              = "Inbound"
      access                 = "Allow"
      protocol               = "Tcp"
      source_port_range      = "*"
      destination_port_range = "22"
    }
  ]
}
