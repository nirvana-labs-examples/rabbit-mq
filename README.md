<div align="center">
  <a href="https://nirvanalabs.io">
    <img src="https://nirvanalabs.io/brand-kit/logo/nirvana-logo-color-black-text.svg" alt="Nirvana Labs" width="320" />
  </a>

  [Sign Up](https://nirvanalabs.io/sign-up) · [Docs](https://docs.nirvanalabs.io) · [API](https://docs.nirvanalabs.io/api) · [Examples](https://github.com/nirvana-labs-examples) · [Terraform](https://registry.terraform.io/providers/nirvana-labs/nirvana/latest) · [TypeScript SDK](https://www.npmjs.com/package/@nirvana-labs/nirvana) · [Go SDK](https://github.com/Nirvana-Labs/nirvana-go) · [CLI](https://github.com/nirvana-labs/nirvana-cli) · [MCP](https://www.npmjs.com/package/@nirvana-labs/nirvana-mcp)
</div>

---

# RabbitMQ on Nirvana Labs

Terraform & Ansible example for deploying a RabbitMQ message broker with management UI on Nirvana Labs.

![RabbitMQ Management UI](assets/screenshot.png)

## Architecture

```
+---------------------------------------------------------------------+
|                      Nirvana VPC (10.x.x.x/24)                      |
|                                                                     |
|  +---------------------------------------------------------------+  |
|  |                      RabbitMQ Server                          |  |
|  |                        (Public IP)                            |  |
|  |                                                               |  |
|  |   +---------------+        +---------------------------+      |  |
|  |   |     AMQP      |        |      Management UI        |      |  |
|  |   |     :5672     |        |         :15672            |      |  |
|  |   |               |        |                           |      |  |
|  |   |   Producers   |        |    Web-based monitoring   |      |  |
|  |   |   Consumers   |        |    Queue management       |      |  |
|  |   |   Queues      |        |    User administration    |      |  |
|  |   +---------------+        +---------------------------+      |  |
|  +---------------------------------------------------------------+  |
|                                                                     |
+---------------------------------------------------------------------+
                                 |
                                 | Internet
                                 v
                      +--------------------+
                      |     Your Apps      |
                      |                    |
                      |    - Publishers    |
                      |    - Consumers     |
                      |    - Admin access  |
                      +--------------------+
```

## How It Works

1. **Terraform** provisions a VPC with firewall rules and a VM
2. **Ansible** installs and configures RabbitMQ with the management plugin
3. **Management UI** provides web-based monitoring and administration
4. **AMQP** endpoint ready for your applications to connect

## Prerequisites

- [Terraform](https://www.terraform.io/downloads.html) >= 1.0
- [Ansible](https://docs.ansible.com/ansible/latest/installation_guide/intro_installation.html) >= 2.9
- [Nirvana Labs API Key](https://console.nirvanalabs.io)
- SSH key pair

## Quick Start

### 1. Configure Terraform

```bash
cd terraform

cat > terraform.tfvars << EOF
project_id     = "your-project-id"
ssh_public_key = "ssh-ed25519 AAAA... user@host"
EOF

export NIRVANA_LABS_API_KEY="your-api-key"
```

### 2. Deploy Infrastructure

```bash
terraform init
terraform apply
```

### 3. Generate Ansible Inventory

```bash
cd ..
chmod +x scripts/generate-inventory.sh
./scripts/generate-inventory.sh
```

### 4. Run Ansible Playbook

```bash
cd ansible

# Optional: Set custom credentials (defaults: admin/admin123)
export RABBITMQ_ADMIN_USER="admin"
export RABBITMQ_ADMIN_PASS="your-secure-password"

ansible-playbook playbook.yml
```

### 5. Access RabbitMQ

Open the Management UI in your browser:
```
http://<PUBLIC_IP>:15672
```

Login with your configured credentials (default: admin/admin123).

## Configuration

### Terraform Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `instance_type` | `n1-standard-2` | VM instance type |
| `boot_volume_size` | `64` | Boot volume size in GB |
| `vm_name_prefix` | `rabbitmq` | Prefix for VM names |

### Environment Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `RABBITMQ_ADMIN_USER` | `admin` | Admin username |
| `RABBITMQ_ADMIN_PASS` | `admin123` | Admin password |

## What Gets Deployed

| Resource | Description |
|----------|-------------|
| VPC | Private network for RabbitMQ |
| VM | Ubuntu 24.04 with RabbitMQ server |
| Firewall Rules | SSH, AMQP, Management UI |

## Ports

| Port | Protocol | Service |
|------|----------|---------|
| 22 | TCP | SSH |
| 5672 | TCP | AMQP (message broker) |
| 15672 | TCP | Management UI (HTTP) |

## Usage Examples

### Python Publisher

```python
import pika

connection = pika.BlockingConnection(
    pika.ConnectionParameters(
        host='<PUBLIC_IP>',
        credentials=pika.PlainCredentials('admin', 'admin123')
    )
)
channel = connection.channel()
channel.queue_declare(queue='hello')
channel.basic_publish(exchange='', routing_key='hello', body='Hello World!')
connection.close()
```

### Python Consumer

```python
import pika

connection = pika.BlockingConnection(
    pika.ConnectionParameters(
        host='<PUBLIC_IP>',
        credentials=pika.PlainCredentials('admin', 'admin123')
    )
)
channel = connection.channel()
channel.queue_declare(queue='hello')

def callback(ch, method, properties, body):
    print(f"Received: {body}")

channel.basic_consume(queue='hello', on_message_callback=callback, auto_ack=True)
channel.start_consuming()
```

## Cleanup

```bash
cd terraform
terraform destroy
```

## Security Notes

- Change the default admin password in production
- Consider restricting firewall rules to specific IP ranges
- Use TLS for production deployments
- Enable RabbitMQ authentication mechanisms as needed

## Resources

- [RabbitMQ Documentation](https://www.rabbitmq.com/documentation.html)
- [RabbitMQ Management Plugin](https://www.rabbitmq.com/management.html)
- [Nirvana Labs Documentation](https://docs.nirvanalabs.io)

## License

Apache 2.0 — see [LICENSE](LICENSE.md).
