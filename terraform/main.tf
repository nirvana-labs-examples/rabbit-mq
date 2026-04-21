terraform {
  required_providers {
    nirvana = {
      source = "nirvana-labs/nirvana"
    }
  }
}

provider "nirvana" {}

# VPC for RabbitMQ
resource "nirvana_networking_vpc" "rabbitmq" {
  name        = var.vpc_name
  region      = var.region
  project_id  = var.project_id
  subnet_name = "${var.vpc_name}-subnet"
  tags        = var.tags
}

# Firewall rule - SSH access
resource "nirvana_networking_firewall_rule" "rabbitmq_ssh" {
  vpc_id              = nirvana_networking_vpc.rabbitmq.id
  name                = "rabbitmq-ssh"
  protocol            = "tcp"
  source_address      = "0.0.0.0/0"
  destination_address = nirvana_networking_vpc.rabbitmq.subnet.cidr
  destination_ports   = ["22"]
  tags                = var.tags
}

# Firewall rule - AMQP (5672)
resource "nirvana_networking_firewall_rule" "rabbitmq_amqp" {
  vpc_id              = nirvana_networking_vpc.rabbitmq.id
  name                = "rabbitmq-amqp"
  protocol            = "tcp"
  source_address      = "0.0.0.0/0"
  destination_address = nirvana_networking_vpc.rabbitmq.subnet.cidr
  destination_ports   = ["5672"]
  tags                = var.tags
}

# Firewall rule - Management UI (15672)
resource "nirvana_networking_firewall_rule" "rabbitmq_management" {
  vpc_id              = nirvana_networking_vpc.rabbitmq.id
  name                = "rabbitmq-management"
  protocol            = "tcp"
  source_address      = "0.0.0.0/0"
  destination_address = nirvana_networking_vpc.rabbitmq.subnet.cidr
  destination_ports   = ["15672"]
  tags                = var.tags
}

# RabbitMQ VM
resource "nirvana_compute_vm" "rabbitmq" {
  name              = "${var.vm_name_prefix}-server"
  project_id        = var.project_id
  region            = var.region
  subnet_id         = nirvana_networking_vpc.rabbitmq.subnet.id
  public_ip_enabled = true
  os_image_name     = var.os_image
  instance_type     = var.instance_type

  boot_volume = {
    size = var.boot_volume_size
    type = "abs"
    tags = var.tags
  }

  ssh_key = {
    public_key = var.ssh_public_key
  }

  tags = var.tags
}
