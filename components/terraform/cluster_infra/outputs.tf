output "network_id" {
  description = "ID du réseau privé. C'est à lui qu'on raccrocherait un vSwitch Robot pour joindre des serveurs dédiés."
  value       = module.cluster_infra.network_id
}

output "nodes" {
  description = "Les machines provisionnées, keyées par hostname."
  value       = module.cluster_infra.nodes
}

output "load_balancers" {
  description = "Les Load Balancers créés, keyés par nom logique (id, ipv4, ipv6, services)."
  value       = module.cluster_infra.load_balancers
}

output "dns_records" {
  description = "Les enregistrements DNS créés : nom pleinement qualifié -> valeur."
  value = {
    for key, r in hcloud_zone_rrset.this : key => {
      fqdn   = "${r.name}.${r.zone}"
      type   = r.type
      ttl    = r.ttl
      values = [for rec in r.records : rec.value]
    }
  }
}
