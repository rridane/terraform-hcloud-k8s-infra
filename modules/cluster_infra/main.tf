/**
 * Composition : assemble les sous-modules et câble leurs dépendances.
 * Ne crée aucune ressource directement.
 */

module "network" {
  source = "../sub_modules/network"

  name        = "${var.resource_prefix}-net"
  cidr        = var.network.cidr
  subnet_cidr = var.network.subnet_cidr
  zone        = var.network.zone
  labels      = var.network.labels
}

module "node_pool" {
  source   = "../sub_modules/node-pool"
  for_each = var.node_pools

  name_prefix = "${var.resource_prefix}-${each.key}"
  node_count  = each.value.count
  server_type = each.value.server_type
  image       = coalesce(each.value.image, var.image)
  location    = coalesce(each.value.location, var.location)

  labels          = each.value.labels
  placement_group = each.value.placement_group
  ssh_keys        = var.ssh_keys
  network_id      = module.network.id
  user_data       = file("${path.module}/templates/cloud-init.yaml")

  # Le subnet doit exister avant les machines, sinon pas d'IP privée.
  depends_on = [module.network]
}

module "load_balancer" {
  source   = "../sub_modules/load-balancer"
  for_each = var.load_balancers

  name         = "${var.resource_prefix}-${each.key}"
  type         = each.value.type
  network_zone = coalesce(each.value.network_zone, var.network.zone)
  network_id   = module.network.id

  target_selector         = each.value.target_selector
  use_private_ip          = each.value.use_private_ip
  enable_public_interface = each.value.enable_public_interface
  services                = each.value.services
  labels                  = each.value.labels

  depends_on = [module.network]
}

module "firewall" {
  source   = "../sub_modules/firewall"
  for_each = var.firewalls

  name            = "${var.resource_prefix}-${each.key}"
  target_selector = each.value.target_selector
  rules           = each.value.rules
  labels          = each.value.labels
}
