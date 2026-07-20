<!-- BEGIN_TF_DOCS -->
Réseau privé et son subnet.

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.5 |
| hcloud | ~> 1.48 |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| cidr | CIDR du réseau privé. | `string` | n/a | yes |
| name | Nom Hetzner du réseau. | `string` | n/a | yes |
| subnet\_cidr | CIDR du subnet, inclus dans `cidr`. Les IP privées en viennent. | `string` | n/a | yes |
| zone | Zone réseau du subnet (eu-central, us-east...). | `string` | n/a | yes |
| labels | Labels Hetzner du réseau. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| cidr | CIDR du réseau. |
| id | ID du réseau. |
| name | Nom du réseau. |
| subnet\_id | ID du subnet. |
| zone | Zone réseau du subnet. |

## Resources

| Name | Type |
|------|------|
| [hcloud_network.this](https://registry.terraform.io/providers/hetznercloud/hcloud/latest/docs/resources/network) | resource |
| [hcloud_network_subnet.this](https://registry.terraform.io/providers/hetznercloud/hcloud/latest/docs/resources/network_subnet) | resource |
<!-- END_TF_DOCS -->