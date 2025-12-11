resource "azurerm_resource_group" "project-rg" {
  name     = "project-rg"
  location = "Central India"
}

resource "azurerm_virtual_network" "vnet" {
  name                = "project-vnet"
  address_space       = ["10.0.0.0/16"]
  location            = azurerm_resource_group.project-rg.location
  resource_group_name = azurerm_resource_group.project-rg.name
}


resource "azurerm_subnet" "subnet1" {
  name                 = "subnet01"
  resource_group_name  = azurerm_resource_group.project-rg.name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = ["10.0.1.0/24"]
}

resource "azurerm_public_ip" "pip" {
  name                = "project-pip"
  location            = azurerm_resource_group.project-rg.location
  resource_group_name = azurerm_resource_group.project-rg.name
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_network_security_group" "nsg" {
  name                = "vm-nsg"
  location            = azurerm_resource_group.project-rg.location
  resource_group_name = azurerm_resource_group.project-rg.name

  security_rule {
    name                       = "Allow-Http-Inbound"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "80"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "Allow-SSH-Inbound"
    priority                   = 110
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
}

resource "azurerm_network_interface_security_group_association" "nsg-assoc" {
  network_interface_id      = azurerm_network_interface.nic1.id
  network_security_group_id = azurerm_network_security_group.nsg.id
}

resource "azurerm_network_interface" "nic1" {
  name                = "example-nic"
  location            = azurerm_resource_group.project-rg.location
  resource_group_name = azurerm_resource_group.project-rg.name
 
  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.subnet1.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.pip.id
  }
}
resource "azurerm_virtual_machine" "vm1" {
  name                             = "capstone-vm"
  location                         = azurerm_resource_group.project-rg.location
  resource_group_name              = azurerm_resource_group.project-rg.name
  network_interface_ids            = [azurerm_network_interface.nic1.id]
  vm_size                          = "Standard_B2s"
  delete_os_disk_on_termination    = true
  delete_data_disks_on_termination = true
  storage_os_disk {
    name              = "mysql-disk"
    caching           = "ReadWrite"
    create_option     = "FromImage"
    managed_disk_type = "Standard_LRS"
  }
  storage_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts"
    version   = "latest"
  }
  os_profile {
    computer_name  = "hostname"
    admin_username = "aditya"
    admin_password = "Password@12345"
  }
  os_profile_linux_config {
    disable_password_authentication = false
  }
    tags = {
        environment = "Development"
    }
  connection {
      type        = "ssh"
      host        = azurerm_public_ip.pip.ip_address
      user        = "aditya"
      password    = "Password@12345"
    }

  provisioner "file" {
    source      = "init_db.sql"
    destination = "/tmp/init_db.sql"
  }

    provisioner "file" {
    source      = "docker-compose.yaml"
    destination = "/tmp/docker-compose.yaml"
  }

  provisioner "remote-exec" {
    inline = [
      "sudo apt-get update -y",
      "sudo apt-get install -y docker.io docker-compose",
      "mkdir /home/aditya/app",
      "cp /tmp/init_db.sql app/init_db.sql",
      "cp /tmp/docker-compose.yaml app/docker-compose.yaml",
      "cd /home/aditya/app",
      "sudo docker-compose up -d"
      
    ]    
  }
}
 
 