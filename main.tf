resource "azurerm_resource_group" "rg" {
  name     = "rg"
  location = "central india"
}

resource "azurerm_virtual_network" "vir" {
  depends_on          = [azurerm_resource_group.rg]
  name                = "vir"
  address_space       = ["10.0.0.0/16"]
  resource_group_name = "rg"
  location            = "central india"
}

resource "azurerm_subnet" "sub7" {
  depends_on           = [azurerm_virtual_network.vir]
  name                 = "sub"
  resource_group_name  = "rg"
  virtual_network_name = "vir"
  address_prefixes     = ["10.0.2.0/24"]
}
resource "azurerm_public_ip" "pip" {
  depends_on          = [azurerm_resource_group.rg]
  name                = "pip"
  resource_group_name = "rg"
  location            = "central india"
  allocation_method   = "Static"
}

resource "azurerm_network_interface" "nic" {
  depends_on          = [azurerm_subnet.sub7, azurerm_public_ip.pip]
  name                = "nic"
  resource_group_name = "rg"
  location            = "central india"

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.sub7.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.pip.id
  }
}

resource "azurerm_linux_virtual_machine" "vir-mac" {
  depends_on                      = [azurerm_network_interface.nic]
  name                            = "vir-mac"
  resource_group_name             = "rg"
  location                        = "central india"
  size                            = "Standard_D2s_v3"
  admin_username                  = "username"
  disable_password_authentication = false
  admin_password                  = "uniqe@987"
  network_interface_ids           = [azurerm_network_interface.nic.id]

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