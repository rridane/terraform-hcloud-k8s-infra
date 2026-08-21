variable "resource_prefix" {
  description = <<-EOT
    Préfixe de toutes les ressources :
      <prefix>-net, <prefix>-<lb>, <prefix>-<firewall>,
      <prefix>-<pool> (placement group), <prefix>-<pool>-<index> (machines).
  EOT
  type        = string
}

variable "node_pools" {
  description = <<-EOT
    Pools de machines. `role` vaut "server" (control-plane + etcd) ou "agent" ;
    il ne sert qu'au dimensionnement et n'a aucun lien avec `labels`.
    `labels` sont les labels Hetzner, appliqués tels quels : ce sont eux que
    matchent les `target_selector` des LB et des firewalls.
  EOT

  type = map(object({
    role            = string
    count           = number
    server_type     = string
    labels          = map(string)
    location        = optional(string)
    image           = optional(string)
    placement_group = optional(bool, false)
  }))

  validation {
    condition     = alltrue([for p in var.node_pools : contains(["server", "agent"], p.role)])
    error_message = "node_pools[*].role doit valoir \"server\" ou \"agent\"."
  }

  validation {
    condition     = alltrue([for p in var.node_pools : p.count >= 0])
    error_message = "node_pools[*].count doit être >= 0."
  }

  validation {
    condition     = sum(concat([0], [for p in var.node_pools : p.count if p.role == "server"])) >= 3
    error_message = "Il faut au moins 3 nœuds de role \"server\" : tous les clusters sont HA."
  }

  validation {
    condition     = sum(concat([0], [for p in var.node_pools : p.count if p.role == "server"])) % 2 == 1
    error_message = "Le nombre de nœuds \"server\" doit être impair (quorum etcd) : 3, 5, 7..."
  }
}

variable "load_balancers" {
  description = "Load Balancers. Aucun service n'est créé implicitement : ports et health checks sont déclarés ici."

  type = map(object({
    type                    = string
    target_selector         = string
    network_zone            = optional(string)
    use_private_ip          = optional(bool, true)
    enable_public_interface = optional(bool, true)
    labels                  = optional(map(string), {})

    services = map(object({
      protocol         = string
      listen_port      = number
      destination_port = number
      proxyprotocol    = optional(bool, false)

      health_check = object({
        protocol = string
        port     = number
        interval = number
        timeout  = number
        retries  = number
      })
    }))
  }))

  default = {}

  validation {
    condition     = alltrue([for lb in var.load_balancers : length(lb.services) > 0])
    error_message = "Un Load Balancer sans service n'écoute rien."
  }
}

variable "firewalls" {
  description = "Firewalls. Aucune règle par défaut : ce qui n'est pas écrit n'est pas ouvert."

  type = map(object({
    target_selector = string
    labels          = optional(map(string), {})

    rules = list(object({
      direction       = string
      protocol        = string
      port            = optional(string)
      source_ips      = optional(list(string), [])
      destination_ips = optional(list(string), [])
      description     = optional(string)
    }))
  }))

  default = {}

  # Une source vide trahit le plus souvent une variable d'environnement absente.
  validation {
    condition = alltrue([
      for fw in var.firewalls : alltrue([
        for r in fw.rules : length(r.source_ips) > 0 && alltrue([
          for ip in r.source_ips : can(cidrhost(ip, 0))
        ])
        if r.direction == "in"
      ])
    ])
    error_message = "Chaque règle entrante doit déclarer au moins un `source_ips`, et chaque entrée doit être un CIDR valide."
  }
}

variable "network" {
  description = "Le réseau privé. `zone` sert aussi de zone par défaut aux Load Balancers."

  type = object({
    cidr        = string
    subnet_cidr = string
    zone        = optional(string, "eu-central")
    labels      = optional(map(string), {})
  })

  validation {
    condition     = can(cidrhost(var.network.cidr, 0)) && can(cidrhost(var.network.subnet_cidr, 0))
    error_message = "network.cidr et network.subnet_cidr doivent être des CIDR valides."
  }

  validation {
    condition = try(
      tonumber(split("/", var.network.subnet_cidr)[1])
      >= tonumber(split("/", var.network.cidr)[1]),
      true # CIDR malformé : signalé par la validation ci-dessus.
    )
    error_message = "network.subnet_cidr doit avoir un préfixe plus long que network.cidr (ex. /24 dans /16) ; l'inclusion réelle est vérifiée par l'API Hetzner."
  }
}

variable "location" {
  description = "Localisation par défaut des machines, surchargeable par pool."
  type        = string
  default     = "fsn1"
}

variable "image" {
  description = "Image par défaut des machines, surchargeable par pool."
  type        = string
  default     = "ubuntu-24.04"
}

variable "ssh_keys" {
  description = "Noms de clés SSH présentes dans le projet Hetzner."
  type        = list(string)
  default     = []
}
