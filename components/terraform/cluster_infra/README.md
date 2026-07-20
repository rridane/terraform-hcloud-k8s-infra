<!-- BEGIN_TF_DOCS -->
Composant Atmos : enveloppe le module et y ajoute les enregistrements DNS.
Toute la configuration vient des stacks YAML.

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.5 |
| hcloud | ~> 1.54 |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| hcloud\_token | Token API Hetzner. À passer via TF\_VAR\_hcloud\_token. | `string` | n/a | yes |
| network | Le réseau privé. | ```object({ cidr = string subnet_cidr = string zone = optional(string, "eu-central") labels = optional(map(string), {}) })``` | n/a | yes |
| node\_pools | Pools de machines. | ```map(object({ role = string count = number server_type = string labels = map(string) location = optional(string) image = optional(string) placement_group = optional(bool, false) }))``` | n/a | yes |
| resource\_prefix | Préfixe de toutes les ressources. | `string` | n/a | yes |
| dns\_records | Enregistrements pointant sur un Load Balancer. La zone doit préexister dans le même projet Hetzner. Vide par défaut. | ```map(object({ zone = string name = string load_balancer = string type = optional(string, "A") ttl = optional(number, 60) }))``` | `{}` | no |
| firewalls | Firewalls et leurs règles. | ```map(object({ target_selector = string labels = optional(map(string), {}) rules = list(object({ direction = string protocol = string port = optional(string) source_ips = optional(list(string), []) destination_ips = optional(list(string), []) description = optional(string) })) }))``` | `{}` | no |
| image | Image par défaut des machines. | `string` | `"ubuntu-24.04"` | no |
| load\_balancers | Load Balancers et leurs services. | ```map(object({ type = string target_selector = string network_zone = optional(string) use_private_ip = optional(bool, true) enable_public_interface = optional(bool, true) labels = optional(map(string), {}) services = map(object({ protocol = string listen_port = number destination_port = number proxyprotocol = optional(bool, false) health_check = object({ protocol = string port = number interval = number timeout = number retries = number }) })) }))``` | `{}` | no |
| location | Localisation par défaut des machines. | `string` | `"fsn1"` | no |
| ssh\_keys | Noms de clés SSH présentes dans le projet Hetzner. | `list(string)` | `[]` | no |

## Outputs

| Name | Description |
|------|-------------|
| dns\_records | Les enregistrements DNS créés : nom pleinement qualifié -> valeur. |
| load\_balancers | Les Load Balancers créés, keyés par nom logique (id, ipv4, ipv6, services). |
| network\_id | ID du réseau privé. C'est à lui qu'on raccrocherait un vSwitch Robot pour joindre des serveurs dédiés. |
| nodes | Les machines provisionnées, keyées par hostname. |

## Resources

| Name | Type |
|------|------|
| [hcloud_zone_rrset.this](https://registry.terraform.io/providers/hetznercloud/hcloud/latest/docs/resources/zone_rrset) | resource |
<!-- END_TF_DOCS -->