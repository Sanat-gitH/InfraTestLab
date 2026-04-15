resource "azurerm_resource_group" "rg" {
    for_each = var.vm
  name     = each.value.rg_name
  location = each.value.location
}
resource "azurerm_virtual_network" "vnet" {
    depends_on = [ azurerm_resource_group.rg ]
    for_each = var.vm
  name                = each.value.vnet
  address_space       = ["10.0.0.0/16"]
  location            = each.value.location
  resource_group_name = each.value.rg_name
}
resource "azurerm_subnet" "abcd" {
    depends_on = [ azurerm_virtual_network.vnet ]
    for_each = var.vm
  name                 = each.value.subnet_name
  resource_group_name  = each.value.rg_name
  virtual_network_name = each.value.vnet
  address_prefixes     = ["10.0.1.0/24"]
}
resource "azurerm_network_interface" "nic" {
    depends_on = [ azurerm_subnet.abcd ]
    for_each = var.vm
  name                = each.value.nic_name
  location            = each.value.location
  resource_group_name = each.value.rg_name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.abcd[each.key].id
    private_ip_address_allocation = "Dynamic"
  }
}
resource "azurerm_public_ip" "pip" {
    depends_on = [ azurerm_network_interface.nic ]
    for_each = var.vm
  name                = each.value.pip_name
  resource_group_name = each.value.rg_name
  location            = each.value.location
  allocation_method   = "Static"
}

resource "azurerm_linux_virtual_machine" "vm" {
    depends_on = [ azurerm_public_ip.pip] 
    for_each = var.vm
  name                = each.value.vm_name
  resource_group_name = each.value.rg_name
  location            = each.value.location
  size                = "Standard_DC1ds_v3"
  admin_username      = each.value.admin_username
    admin_password      = each.value.admin_password
disable_password_authentication = false
    network_interface_ids = [
    azurerm_network_interface.nic[each.key].id,
  ]



  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }
}