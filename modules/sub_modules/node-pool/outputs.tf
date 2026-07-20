output "nodes" {
  description = "Les machines du pool, keyées par nom d'hôte."
  value = {
    for s in hcloud_server.this : s.name => {
      id         = s.id
      ipv4       = s.ipv4_address
      private_ip = one([for n in s.network : n.ip])
      location   = s.location
      labels     = s.labels
    }
  }
}

output "placement_group_id" {
  description = "ID du placement group, null si le pool n'en a pas."
  value       = one(hcloud_placement_group.this[*].id)
}
