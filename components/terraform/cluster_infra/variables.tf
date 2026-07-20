variable "hcloud_token" {
  description = "Token API Hetzner. À passer via TF_VAR_hcloud_token."
  type        = string
  sensitive   = true
}

variable "resource_prefix" {
  description = "Préfixe de toutes les ressources."
  type        = string
}

variable "node_pools" {
  description = "Pools de machines."
  type = map(object({
    role            = string
    count           = number
    server_type     = string
    labels          = map(string)
    location        = optional(string)
    image           = optional(string)
    placement_group = optional(bool, false)
  }))
}

variable "load_balancers" {
  description = "Load Balancers et leurs services."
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
}

variable "firewalls" {
  description = "Firewalls et leurs règles."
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
}

variable "dns_records" {
  description = <<-EOT
    Enregistrements pointant sur un Load Balancer. La zone doit préexister dans
    le même projet Hetzner. Vide par défaut.
  EOT
  type = map(object({
    zone          = string
    name          = string
    load_balancer = string
    type          = optional(string, "A")
    ttl           = optional(number, 60)
  }))
  default = {}
}

variable "network" {
  description = "Le réseau privé."
  type = object({
    cidr        = string
    subnet_cidr = string
    zone        = optional(string, "eu-central")
    labels      = optional(map(string), {})
  })
}

variable "location" {
  description = "Localisation par défaut des machines."
  type        = string
  default     = "fsn1"
}

variable "image" {
  description = "Image par défaut des machines."
  type        = string
  default     = "ubuntu-24.04"
}

variable "ssh_keys" {
  description = "Noms de clés SSH présentes dans le projet Hetzner."
  type        = list(string)
  default     = []
}
