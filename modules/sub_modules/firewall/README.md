<!-- BEGIN_TF_DOCS -->
Un firewall et son attachement, par label selector.

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.5 |
| hcloud | ~> 1.48 |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| name | Nom Hetzner du firewall. | `string` | n/a | yes |
| rules | Règles. Aucune n'est ajoutée implicitement. | ```list(object({ direction = string protocol = string port = optional(string) source_ips = optional(list(string), []) destination_ips = optional(list(string), []) description = optional(string) }))``` | n/a | yes |
| target\_selector | Label selector des machines auxquelles le firewall s'applique. | `string` | n/a | yes |
| labels | Labels Hetzner du firewall. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| id | n/a |
| name | n/a |

## Resources

| Name | Type |
|------|------|
| [hcloud_firewall.this](https://registry.terraform.io/providers/hetznercloud/hcloud/latest/docs/resources/firewall) | resource |
| [hcloud_firewall_attachment.this](https://registry.terraform.io/providers/hetznercloud/hcloud/latest/docs/resources/firewall_attachment) | resource |
<!-- END_TF_DOCS -->