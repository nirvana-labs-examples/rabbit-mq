output "rabbitmq_public_ip" {
  description = "Public IP of RabbitMQ server"
  value       = nirvana_compute_vm.rabbitmq.public_ip
}

output "rabbitmq_private_ip" {
  description = "Private IP of RabbitMQ server"
  value       = nirvana_compute_vm.rabbitmq.private_ip
}

output "vpc_cidr" {
  description = "VPC CIDR block"
  value       = nirvana_networking_vpc.rabbitmq.subnet.cidr
}

output "management_ui_url" {
  description = "RabbitMQ Management UI URL"
  value       = "http://${nirvana_compute_vm.rabbitmq.public_ip}:15672"
}

output "amqp_url" {
  description = "AMQP connection URL"
  value       = "amqp://${nirvana_compute_vm.rabbitmq.public_ip}:5672"
}
