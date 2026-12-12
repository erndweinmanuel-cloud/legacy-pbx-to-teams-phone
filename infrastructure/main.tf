# ============================================================
# Common naming and resource tags
# ============================================================

locals {
  name_prefix = "${var.project_name}-${var.environment}"

  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
    Purpose     = "Teams Phone Migration Lab"
  }
}

# ============================================================
# Resource Group
# ============================================================

resource "azurerm_resource_group" "main" {
  name     = "rg-${local.name_prefix}"
  location = var.location

  tags = local.common_tags
}

# ============================================================
# Virtual Network
# ============================================================

resource "azurerm_virtual_network" "main" {
  name                = "vnet-${local.name_prefix}"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  address_space       = ["10.50.0.0/16"]

  tags = local.common_tags
}

# ============================================================
# PBX Subnet
# ============================================================

resource "azurerm_subnet" "pbx" {
  name                 = "snet-pbx"
  resource_group_name  = azurerm_resource_group.main.name
  virtual_network_name = azurerm_virtual_network.main.name
  address_prefixes     = ["10.50.1.0/24"]
}

# ============================================================
# SBC Subnet
# ============================================================

resource "azurerm_subnet" "sbc" {
  name                 = "snet-sbc"
  resource_group_name  = azurerm_resource_group.main.name
  virtual_network_name = azurerm_virtual_network.main.name
  address_prefixes     = ["10.50.2.0/24"]
}

# ============================================================
# PBX Network Security Group
# ============================================================

resource "azurerm_network_security_group" "pbx" {
  name                = "nsg-${local.name_prefix}"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name

  # Secure administrative access
  security_rule {
    name                       = "Allow-SSH-Trusted"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = var.allowed_source_ip
    destination_address_prefix = "*"
  }

  # SIP signaling from trusted softphones
  security_rule {
    name                       = "Allow-SIP-Trusted"
    priority                   = 110
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Udp"
    source_port_range          = "*"
    destination_port_range     = "5060"
    source_address_prefix      = var.allowed_source_ip
    destination_address_prefix = "*"
  }

  # RTP media from trusted softphones
  security_rule {
    name                       = "Allow-RTP-Trusted"
    priority                   = 120
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Udp"
    source_port_range          = "*"
    destination_port_range     = "10000-20000"
    source_address_prefix      = var.allowed_source_ip
    destination_address_prefix = "*"
  }

  # SIP signaling from AudioCodes SBC
  security_rule {
    name                       = "Allow-SIP-From-SBC"
    priority                   = 130
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Udp"
    source_port_range          = "*"
    destination_port_range     = "5060"
    source_address_prefix      = "10.50.2.4/32"
    destination_address_prefix = "10.50.1.10/32"
  }

  # RTP media from AudioCodes SBC
  security_rule {
    name                       = "Allow-RTP-From-SBC"
    priority                   = 140
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Udp"
    source_port_range          = "*"
    destination_port_range     = "10000-20000"
    source_address_prefix      = "10.50.2.4/32"
    destination_address_prefix = "10.50.1.10/32"
  }

  # Explicitly deny all other inbound traffic
  security_rule {
    name                       = "Deny-All-Inbound"
    priority                   = 4000
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  tags = local.common_tags
}

# ============================================================
# SBC Network Security Group
# ============================================================

resource "azurerm_network_security_group" "sbc" {
  name                = "nsg-sbc-migration-lab"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name

  # Restrict administrative access to trusted source
  security_rule {
    name                       = "Allow-Management-Trusted"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_ranges    = ["22", "443"]
    source_address_prefix      = var.allowed_source_ip
    destination_address_prefix = "*"
  }

  # SIP signaling from Asterisk PBX
  security_rule {
    name                       = "Allow-SIP-From-PBX"
    priority                   = 110
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Udp"
    source_port_range          = "*"
    destination_port_range     = "5060"
    source_address_prefix      = "10.50.1.10/32"
    destination_address_prefix = "10.50.2.4/32"
  }

  # RTP media from Asterisk PBX
  security_rule {
    name                       = "Allow-RTP-From-PBX"
    priority                   = 120
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Udp"
    source_port_range          = "*"
    destination_port_range     = "6000-6099"
    source_address_prefix      = "10.50.1.10/32"
    destination_address_prefix = "10.50.2.4/32"
  }

  # SIP TLS signaling from Microsoft Teams Direct Routing
  security_rule {
    name                       = "Allow-SIP-From-Teams"
    priority                   = 130
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "5061"
    source_address_prefixes    = ["52.112.0.0/14", "52.120.0.0/14"]
    destination_address_prefix = "10.50.2.4/32"
  }

  # SRTP media from Microsoft Teams media processors
  security_rule {
    name                       = "Allow-SRTP-From-Teams"
    priority                   = 140
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Udp"
    source_port_range          = "*"
    destination_port_range     = "7000-7099"
    source_address_prefixes    = ["52.112.0.0/14", "52.120.0.0/14"]
    destination_address_prefix = "10.50.2.4/32"
  }

  # Explicitly deny all other inbound traffic
  security_rule {
    name                       = "Deny-All-Inbound"
    priority                   = 4000
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  tags = local.common_tags
}

# ============================================================
# PBX Subnet NSG Association
# ============================================================

resource "azurerm_subnet_network_security_group_association" "pbx" {
  subnet_id                 = azurerm_subnet.pbx.id
  network_security_group_id = azurerm_network_security_group.pbx.id
}

# ============================================================
# SBC Subnet NSG Association
# ============================================================

resource "azurerm_subnet_network_security_group_association" "sbc" {
  subnet_id                 = azurerm_subnet.sbc.id
  network_security_group_id = azurerm_network_security_group.sbc.id
}

# ============================================================
# Public IP Address
# ============================================================

resource "azurerm_public_ip" "pbx" {
  name                = "pip-${local.name_prefix}"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  allocation_method   = "Static"
  sku                 = "Standard"

  tags = local.common_tags
}

# ============================================================
# Network Interface
# ============================================================

resource "azurerm_network_interface" "pbx" {
  name                = "nic-${local.name_prefix}"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name

  ip_configuration {
    name                          = "ipconfig-pbx"
    subnet_id                     = azurerm_subnet.pbx.id
    private_ip_address_allocation = "Static"
    private_ip_address            = "10.50.1.10"
    public_ip_address_id          = azurerm_public_ip.pbx.id
  }

  tags = local.common_tags
}

# ============================================================
# Ubuntu Linux VM - Asterisk PBX
# ============================================================

resource "azurerm_linux_virtual_machine" "pbx" {
  name                = "vm-${local.name_prefix}"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  size                = var.vm_size
  admin_username      = var.admin_username

  network_interface_ids = [
    azurerm_network_interface.pbx.id
  ]

  disable_password_authentication = true

  admin_ssh_key {
    username   = var.admin_username
    public_key = var.ssh_public_key
  }

  os_disk {
    name                 = "osdisk-${local.name_prefix}"
    caching              = "ReadWrite"
    storage_account_type = "StandardSSD_LRS"
    disk_size_gb         = 30
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "ubuntu-24_04-lts"
    sku       = "server"
    version   = "latest"
  }

  boot_diagnostics {}

  depends_on = [
    azurerm_subnet_network_security_group_association.pbx
  ]

  tags = local.common_tags
}