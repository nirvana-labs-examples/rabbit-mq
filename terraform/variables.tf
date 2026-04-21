variable "project_id" {
  description = "Nirvana Labs project ID"
  type        = string
}

variable "ssh_public_key" {
  description = "SSH public key for VM access"
  type        = string
}

variable "region" {
  description = "Region to deploy resources"
  type        = string
  default     = "us-sva-2"
}

variable "vpc_name" {
  description = "Name for the VPC"
  type        = string
  default     = "rabbitmq-vpc"
}

variable "instance_type" {
  description = "VM instance type"
  type        = string
  default     = "n1-standard-2"
}

variable "boot_volume_size" {
  description = "Boot volume size in GB"
  type        = number
  default     = 64
}

variable "os_image" {
  description = "Operating system image"
  type        = string
  default     = "ubuntu-noble-2025-10-01"
}

variable "vm_name_prefix" {
  description = "Prefix for VM names"
  type        = string
  default     = "rabbitmq"
}

variable "tags" {
  description = "Tags to apply to all resources"
  type        = list(string)
  default     = ["rabbitmq", "example"]
}
