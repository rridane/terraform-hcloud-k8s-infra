output "id" {
  description = "ID du Load Balancer."
  value       = hcloud_load_balancer.this.id
}

output "name" {
  description = "Nom du Load Balancer."
  value       = hcloud_load_balancer.this.name
}

output "ipv4" {
  description = "IPv4 publique. Sans objet si enable_public_interface = false."
  value       = hcloud_load_balancer.this.ipv4
}

output "ipv6" {
  description = "IPv6 publique."
  value       = hcloud_load_balancer.this.ipv6
}

output "private_ip" {
  description = "IP dans le réseau privé. La seule joignable si le LB est privé."
  value       = hcloud_load_balancer_network.this.ip
}

output "public" {
  description = "Le LB est-il exposé sur Internet ?"
  value       = var.enable_public_interface
}

output "network_zone" {
  description = "Zone du Load Balancer."
  value       = hcloud_load_balancer.this.network_zone
}

output "services" {
  description = "Noms des services déclarés."
  value       = keys(var.services)
}
