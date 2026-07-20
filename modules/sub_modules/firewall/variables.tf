variable "name" {
  description = "Nom Hetzner du firewall."
  type        = string
}

variable "target_selector" {
  description = "Label selector des machines auxquelles le firewall s'applique."
  type        = string
}

variable "rules" {
  description = "Règles. Aucune n'est ajoutée implicitement."

  type = list(object({
    direction       = string
    protocol        = string
    port            = optional(string)
    source_ips      = optional(list(string), [])
    destination_ips = optional(list(string), [])
    description     = optional(string)
  }))
}

variable "labels" {
  description = "Labels Hetzner du firewall."
  type        = map(string)
  default     = {}
}
