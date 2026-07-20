output "id" {
  description = "ID du réseau."
  value       = hcloud_network.this.id
}

output "name" {
  description = "Nom du réseau."
  value       = hcloud_network.this.name
}

output "cidr" {
  description = "CIDR du réseau."
  value       = hcloud_network.this.ip_range
}

output "subnet_id" {
  description = "ID du subnet."
  value       = hcloud_network_subnet.this.id
}

output "zone" {
  description = "Zone réseau du subnet."
  value       = hcloud_network_subnet.this.network_zone
}
