/**
 * Un Load Balancer : ses services, ses cibles par label selector.
 *
 * Les cibles sont communes à tous les services, mais le health check est par
 * service : une cible peut donc servir un port et pas un autre.
 */

resource "hcloud_load_balancer" "this" {
  name               = var.name
  load_balancer_type = var.type
  network_zone       = var.network_zone
  labels             = var.labels
}

resource "hcloud_load_balancer_network" "this" {
  load_balancer_id        = hcloud_load_balancer.this.id
  network_id              = var.network_id
  enable_public_interface = var.enable_public_interface
}

resource "hcloud_load_balancer_service" "this" {
  for_each = var.services

  load_balancer_id = hcloud_load_balancer.this.id
  protocol         = each.value.protocol
  listen_port      = each.value.listen_port
  destination_port = each.value.destination_port
  proxyprotocol    = each.value.proxyprotocol

  health_check {
    protocol = each.value.health_check.protocol
    port     = each.value.health_check.port
    interval = each.value.health_check.interval
    timeout  = each.value.health_check.timeout
    retries  = each.value.health_check.retries
  }
}

resource "hcloud_load_balancer_target" "this" {
  type             = "label_selector"
  load_balancer_id = hcloud_load_balancer.this.id
  label_selector   = var.target_selector
  use_private_ip   = var.use_private_ip

  depends_on = [hcloud_load_balancer_network.this]
}
