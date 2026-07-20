<!-- BEGIN_TF_DOCS -->
Un pool de machines, et son placement group si demandé.

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.5 |
| hcloud | ~> 1.48 |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| image | Image des machines. | `string` | n/a | yes |
| labels | Labels Hetzner des machines et du placement group. | `map(string)` | n/a | yes |
| location | Localisation. Doit appartenir à la zone du réseau. | `string` | n/a | yes |
| name\_prefix | Préfixe des machines. Nom final : <name\_prefix>-<index>. | `string` | n/a | yes |
| network\_id | ID du réseau privé auquel rattacher les machines. | `string` | n/a | yes |
| node\_count | Nombre de machines. Nommé ainsi car `count` est réservé par Terraform. | `number` | n/a | yes |
| server\_type | Type de serveur Hetzner (cx23, cx43...). | `string` | n/a | yes |
| placement\_group | Créer un placement group `spread` dédié (max 10 serveurs). | `bool` | `false` | no |
| ssh\_keys | Noms de clés SSH présentes dans le projet Hetzner. | `list(string)` | `[]` | no |
| user\_data | Contenu cloud-init. | `string` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| nodes | Les machines du pool, keyées par nom d'hôte. |
| placement\_group\_id | ID du placement group, null si le pool n'en a pas. |

## Resources

| Name | Type |
|------|------|
| [hcloud_placement_group.this](https://registry.terraform.io/providers/hetznercloud/hcloud/latest/docs/resources/placement_group) | resource |
| [hcloud_server.this](https://registry.terraform.io/providers/hetznercloud/hcloud/latest/docs/resources/server) | resource |
<!-- END_TF_DOCS -->