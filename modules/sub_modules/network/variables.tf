variable "name" {
  description = "Nom Hetzner du réseau."
  type        = string
}

variable "cidr" {
  description = "CIDR du réseau privé."
  type        = string
}

variable "subnet_cidr" {
  description = "CIDR du subnet, inclus dans `cidr`. Les IP privées en viennent."
  type        = string
}

variable "zone" {
  description = "Zone réseau du subnet (eu-central, us-east...)."
  type        = string
}

variable "labels" {
  description = "Labels Hetzner du réseau."
  type        = map(string)
  default     = {}
}
