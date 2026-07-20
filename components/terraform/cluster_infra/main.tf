/**
 * Composant Atmos : enveloppe le module et y ajoute les enregistrements DNS.
 * Toute la configuration vient des stacks YAML.
 */

module "cluster_infra" {
  source = "../../../modules/cluster_infra"

  resource_prefix = var.resource_prefix
  node_pools      = var.node_pools

  load_balancers = var.load_balancers
  firewalls      = var.firewalls

  network = var.network

  location = var.location
  image    = var.image
  ssh_keys = var.ssh_keys
}

# La zone n'est pas gérée ici : partagée entre clusters, elle doit préexister.
resource "hcloud_zone_rrset" "this" {
  for_each = var.dns_records

  zone = each.value.zone
  name = each.value.name
  type = each.value.type
  ttl  = each.value.ttl

  records = [{
    value   = module.cluster_infra.load_balancers[each.value.load_balancer].ipv4
    comment = "LB ${each.value.load_balancer} du cluster ${var.resource_prefix}"
  }]

  lifecycle {
    precondition {
      condition     = contains(keys(var.load_balancers), each.value.load_balancer)
      error_message = "dns_records[\"${each.key}\"].load_balancer vaut \"${each.value.load_balancer}\", absent de load_balancers."
    }
  }
}
