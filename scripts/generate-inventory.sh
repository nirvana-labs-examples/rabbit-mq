#!/bin/bash

# Generate Ansible inventory from Terraform outputs

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

cd "$PROJECT_DIR/terraform"

RABBITMQ_IP=$(terraform output -raw rabbitmq_public_ip)

cat > "$PROJECT_DIR/ansible/inventory.ini" << EOF
[rabbitmq]
rabbitmq ansible_host=${RABBITMQ_IP} ansible_user=ubuntu ansible_ssh_private_key_file=~/.ssh/id_ed25519
EOF

echo "Inventory generated at ansible/inventory.ini"
echo "RabbitMQ Server: ${RABBITMQ_IP}"
