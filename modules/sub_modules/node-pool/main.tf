/**
 * Un pool de machines, et son placement group si demandé.
 */

resource "hcloud_placement_group" "this" {
  count = var.placement_group && var.node_count > 0 ? 1 : 0

  name   = var.name_prefix
  type   = "spread"
  labels = var.labels

  lifecycle {
    precondition {
      condition     = var.node_count <= 10
      error_message = "Hetzner limite un placement group à 10 serveurs, or ce pool en demande ${var.node_count}."
    }
  }
}

resource "hcloud_server" "this" {
  count = var.node_count

  name        = "${var.name_prefix}-${count.index}"
  server_type = var.server_type
  image       = var.image
  location    = var.location
  ssh_keys    = var.ssh_keys
  labels      = var.labels
  user_data   = var.user_data

  placement_group_id = one(hcloud_placement_group.this[*].id)

  network {
    network_id = var.network_id
  }
}
