output "network_id" {
  description = "ID du réseau privé."
  value       = module.network.id
}

output "nodes" {
  description = "Les machines provisionnées, keyées par nom d'hôte."
  value = merge([
    for pool_name, pool in module.node_pool : {
      for name, node in pool.nodes : name => {
        pool       = pool_name
        role       = var.node_pools[pool_name].role
        ipv4       = node.ipv4
        private_ip = node.private_ip
        location   = node.location
        labels     = node.labels
      }
    }
  ]...)
}

output "load_balancers" {
  description = "Les Load Balancers créés, keyés par nom logique."
  value = {
    for key, lb in module.load_balancer : key => {
      id           = lb.id
      name         = lb.name
      ipv4         = lb.ipv4
      ipv6         = lb.ipv6
      private_ip   = lb.private_ip
      public       = lb.public
      network_zone = lb.network_zone
      services     = lb.services
    }
  }
}
