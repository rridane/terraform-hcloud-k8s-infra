variable "name_prefix" {
  description = "Préfixe des machines. Nom final : <name_prefix>-<index>."
  type        = string
}

variable "node_count" {
  description = "Nombre de machines. Nommé ainsi car `count` est réservé par Terraform."
  type        = number
}

variable "server_type" {
  description = "Type de serveur Hetzner (cx23, cx43...)."
  type        = string
}

variable "image" {
  description = "Image des machines."
  type        = string
}

variable "location" {
  description = "Localisation. Doit appartenir à la zone du réseau."
  type        = string
}

variable "network_id" {
  description = "ID du réseau privé auquel rattacher les machines."
  type        = string
}

variable "labels" {
  description = "Labels Hetzner des machines et du placement group."
  type        = map(string)
}

variable "placement_group" {
  description = "Créer un placement group `spread` dédié (max 10 serveurs)."
  type        = bool
  default     = false
}

variable "ssh_keys" {
  description = "Noms de clés SSH présentes dans le projet Hetzner."
  type        = list(string)
  default     = []
}

variable "user_data" {
  description = "Contenu cloud-init."
  type        = string
  default     = null
}
