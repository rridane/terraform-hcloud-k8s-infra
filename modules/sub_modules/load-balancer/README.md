<!-- BEGIN_TF_DOCS -->
Un Load Balancer : ses services, ses cibles par label selector.

Les cibles sont communes à tous les services, mais le health check est par
service : une cible peut donc servir un port et pas un autre.

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.5 |
| hcloud | ~> 1.48 |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| name | Nom Hetzner du Load Balancer. | `string` | n/a | yes |
| network\_id | ID du réseau privé. Requis pour use\_private\_ip. | `string` | n/a | yes |
| network\_zone | Zone du Load Balancer. | `string` | n/a | yes |
| services | Ports écoutés, keyés par nom. Aucun service implicite. | ```map(object({ protocol = string listen_port = number destination_port = number proxyprotocol = optional(bool, false) health_check = object({ protocol = string port = number interval = number timeout = number retries = number }) }))``` | n/a | yes |
| target\_selector | Label selector des machines vers lesquelles rediriger. | `string` | n/a | yes |
| type | Type Hetzner : lb11 (5 services, 25 cibles), lb21, lb31. | `string` | n/a | yes |
| enable\_public\_interface | Exposer le LB sur Internet. `false` = joignable seulement depuis le réseau privé. | `bool` | `true` | no |
| labels | Labels Hetzner du Load Balancer. | `map(string)` | `{}` | no |
| use\_private\_ip | Router vers l'IP privée des cibles. | `bool` | `true` | no |

## Outputs

| Name | Description |
|------|-------------|
| id | ID du Load Balancer. |
| ipv4 | IPv4 publique. Sans objet si enable\_public\_interface = false. |
| ipv6 | IPv6 publique. |
| name | Nom du Load Balancer. |
| network\_zone | Zone du Load Balancer. |
| private\_ip | IP dans le réseau privé. La seule joignable si le LB est privé. |
| public | Le LB est-il exposé sur Internet ? |
| services | Noms des services déclarés. |

## Resources

| Name | Type |
|------|------|
| [hcloud_load_balancer.this](https://registry.terraform.io/providers/hetznercloud/hcloud/latest/docs/resources/load_balancer) | resource |
| [hcloud_load_balancer_network.this](https://registry.terraform.io/providers/hetznercloud/hcloud/latest/docs/resources/load_balancer_network) | resource |
| [hcloud_load_balancer_service.this](https://registry.terraform.io/providers/hetznercloud/hcloud/latest/docs/resources/load_balancer_service) | resource |
| [hcloud_load_balancer_target.this](https://registry.terraform.io/providers/hetznercloud/hcloud/latest/docs/resources/load_balancer_target) | resource |
<!-- END_TF_DOCS -->