variable "name" {
  description = "Nom Hetzner du Load Balancer."
  type        = string
}

variable "type" {
  description = "Type Hetzner : lb11 (5 services, 25 cibles), lb21, lb31."
  type        = string
}

variable "network_zone" {
  description = "Zone du Load Balancer."
  type        = string
}

variable "network_id" {
  description = "ID du réseau privé. Requis pour use_private_ip."
  type        = string
}

variable "target_selector" {
  description = "Label selector des machines vers lesquelles rediriger."
  type        = string
}

variable "use_private_ip" {
  description = "Router vers l'IP privée des cibles."
  type        = bool
  default     = true
}

variable "services" {
  description = "Ports écoutés, keyés par nom. Aucun service implicite."

  type = map(object({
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
}

variable "enable_public_interface" {
  description = "Exposer le LB sur Internet. `false` = joignable seulement depuis le réseau privé."
  type        = bool
  default     = true
}

variable "labels" {
  description = "Labels Hetzner du Load Balancer."
  type        = map(string)
  default     = {}
}
