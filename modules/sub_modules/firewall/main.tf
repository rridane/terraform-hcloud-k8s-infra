/**
 * Un firewall et son attachement, par label selector.
 */

resource "hcloud_firewall" "this" {
  name   = var.name
  labels = var.labels

  dynamic "rule" {
    for_each = var.rules

    content {
      direction       = rule.value.direction
      protocol        = rule.value.protocol
      port            = rule.value.port
      source_ips      = rule.value.source_ips
      destination_ips = rule.value.destination_ips
      description     = rule.value.description
    }
  }
}

resource "hcloud_firewall_attachment" "this" {
  firewall_id     = hcloud_firewall.this.id
  label_selectors = [var.target_selector]
}
