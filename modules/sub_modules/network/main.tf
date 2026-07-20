/**
 * Réseau privé et son subnet.
 */

resource "hcloud_network" "this" {
  name     = var.name
  ip_range = var.cidr
  labels   = var.labels
}

resource "hcloud_network_subnet" "this" {
  network_id   = hcloud_network.this.id
  type         = "cloud"
  network_zone = var.zone
  ip_range     = var.subnet_cidr
}
