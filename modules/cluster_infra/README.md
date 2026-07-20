<!-- BEGIN_TF_DOCS -->
Composition : assemble les sous-modules et câble leurs dépendances.
Ne crée aucune ressource directement.

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.5 |
| hcloud | ~> 1.48 |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| network | Le réseau privé. `zone` sert aussi de zone par défaut aux Load Balancers. | ```object({ cidr = string subnet_cidr = string zone = optional(string, "eu-central") labels = optional(map(string), {}) })``` | n/a | yes |
| node\_pools | Pools de machines. `role` vaut "server" (control-plane + etcd) ou "agent" ; il ne sert qu'au dimensionnement et n'a aucun lien avec `labels`. `labels` sont les labels Hetzner, appliqués tels quels : ce sont eux que matchent les `target_selector` des LB et des firewalls. | ```map(object({ role = string count = number server_type = string labels = map(string) location = optional(string) image = optional(string) placement_group = optional(bool, false) }))``` | n/a | yes |
| resource\_prefix | Préfixe de toutes les ressources :   <prefix>-net, <prefix>-<lb>, <prefix>-<firewall>,   <prefix>-<pool> (placement group), <prefix>-<pool>-<index> (machines). | `string` | n/a | yes |
| firewalls | Firewalls. Aucune règle par défaut : ce qui n'est pas écrit n'est pas ouvert. | ```map(object({ target_selector = string labels = optional(map(string), {}) rules = list(object({ direction = string protocol = string port = optional(string) source_ips = optional(list(string), []) destination_ips = optional(list(string), []) description = optional(string) })) }))``` | `{}` | no |
| image | Image par défaut des machines, surchargeable par pool. | `string` | `"ubuntu-24.04"` | no |
| load\_balancers | Load Balancers. Aucun service n'est créé implicitement : ports et health checks sont déclarés ici. | ```map(object({ type = string target_selector = string network_zone = optional(string) use_private_ip = optional(bool, true) enable_public_interface = optional(bool, true) labels = optional(map(string), {}) services = map(object({ protocol = string listen_port = number destination_port = number proxyprotocol = optional(bool, false) health_check = object({ protocol = string port = number interval = number timeout = number retries = number }) })) }))``` | `{}` | no |
| location | Localisation par défaut des machines, surchargeable par pool. | `string` | `"fsn1"` | no |
| ssh\_keys | Noms de clés SSH présentes dans le projet Hetzner. | `list(string)` | `[]` | no |

## Outputs

| Name | Description |
|------|-------------|
| load\_balancers | Les Load Balancers créés, keyés par nom logique. |
| network\_id | ID du réseau privé. |
| nodes | Les machines provisionnées, keyées par nom d'hôte. |

## Resources

No resources.
<!-- END_TF_DOCS -->