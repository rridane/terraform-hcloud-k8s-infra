# terraform-hcloud-k8s-infra

Provisionne l'infrastructure Hetzner Cloud d'un cluster RKE2 : machines par pools, réseau privé, Load Balancers, firewalls. Configuration des clusters en YAML via [Atmos](https://atmos.tools).

**Ce module ne fait que du provisioning.** Il n'installe pas RKE2, ne pousse pas de CNI, ne configure rien dans le cluster — c'est le rôle d'une couche séparée, qui consomme les outputs `nodes` et `load_balancers`.

## Structure

```
modules/
  cluster_infra/      le module appelable — une composition, zéro ressource
  sub_modules/
    network/          réseau privé + subnet
    node-pool/        un pool de machines (+ son placement group)
    load-balancer/    un LB, ses services et ses cibles
    firewall/         un firewall et son attachement

components/terraform/cluster_infra/   enveloppe Atmos + enregistrements DNS
stacks/deploy/                        un fichier autonome par cluster
```

## Démarrer

**Prérequis** : Terraform >= 1.5, Atmos, un projet Hetzner Cloud.

Côté Hetzner — tout est scopé au **projet** : une clé chargée ailleurs sera invisible.

1. Créer un projet
2. Y générer un token API **Read & Write**
3. Y charger sa clé SSH publique, et retenir son nom

Côté machine :

```bash
cp .env.local.example .env.local     # ou .env.local.fish.example pour fish
$EDITOR .env.local                   # renseigner le token
source .env.local

atmos terraform plan  cluster_infra -s recette
atmos terraform apply cluster_infra -s recette
```

Deux valeurs restent hors du dépôt :

| Variable | Nature | Lue par |
|---|---|---|
| `TF_VAR_hcloud_token` | secret | Terraform |
| `ADMIN_CIDR` | IP personnelle, dynamique | Atmos, via `!env` |

`ADMIN_CIDR` n'est pas une variable Terraform : elle est résolue quand Atmos rend le stack. Si elle manque, `!env` produit une chaîne vide et le module refuse le plan.

## Configurer un cluster

Un fichier par cluster dans `stacks/deploy/`, sans `import` ni héritage : la valeur qu'on lit est la valeur appliquée.

```yaml
name: administration

components:
  terraform:
    cluster_infra:
      vars:
        resource_prefix: administration
        network: { cidr: 10.20.0.0/16, subnet_cidr: 10.20.1.0/24, zone: eu-central }
        ssh_keys: [ma-cle-hetzner]

        node_pools:
          masters:
            role: server          # control-plane + etcd
            count: 3              # impair, >= 3 — validé par le module
            server_type: cx23
            placement_group: true
            labels: { cluster: administration, role: master }
          workers:
            role: agent
            count: 4
            server_type: cx43
            labels: { cluster: administration, role: worker }
```

Trois points qui évitent des surprises :

- **`role` n'est pas `labels.role`.** `role` (`server`/`agent`) sert au dimensionnement du quorum. Le label Hetzner est libre — d'où `master`/`worker`, plus lisibles.
- **Les labels sont appliqués tels quels.** Le module n'en ajoute aucun : c'est à eux que doivent correspondre les `target_selector` des LB et des firewalls.
- **`for_each`, pas `count`.** Redimensionner un pool ou en ajouter un ne réindexe pas les machines existantes.

Rien n'est implicite : ni les ports d'un LB, ni ses health checks, ni une règle de firewall. Ce qui n'est pas écrit n'existe pas.

## Le firewall ne couvre pas les Load Balancers

À savoir avant de croire une règle plus protectrice qu'elle ne l'est. Un firewall Hetzner s'applique **aux serveurs**, et les LB **n'ont pas d'ACL** :

```
Internet --> LB :6443
               |  le LB est un proxy : il ouvre une NOUVELLE connexion,
               v  dont la source est son IP privée
          master :6443   -> matche la règle intra-cluster, pas ADMIN_CIDR
```

`ADMIN_CIDR` ne protège donc que l'accès **direct** à l'IP publique d'un nœud — SSH, essentiellement. Tout service publié derrière un LB public est exposé à Internet.

La seule parade est `enable_public_interface: false`, qui supprime l'interface publique du LB. C'est ce que font les stacks livrés :

| | Exposition |
|---|---|
| LB `api` (6443, 9345) | **privé** — ses seuls clients sont les nœuds |
| LB `ingress` (80, 443) | public — c'est sa raison d'être |
| SSH | firewall, `ADMIN_CIDR` |

On ne perd rien : la valeur du LB API est la bascule HA pour les nœuds, qui l'atteignent par le réseau privé. Pour l'accès humain, un tunnel SSH la conserve :

```bash
ssh -L 6443:<private_ip du LB>:6443 root@<master>
```

Le `tls-san` de RKE2 doit alors inclure l'IP privée du LB.

En secours, si le cluster est hors service, `/etc/rancher/rke2/rke2.yaml` sur un nœud `server` est un kubeconfig cluster-admin complet.

## Outputs

| Output | Contenu |
|---|---|
| `network_id` | ID du réseau privé |
| `nodes` | hostname -> `{ pool, role, ipv4, private_ip, location, labels }` |
| `load_balancers` | nom -> `{ id, ipv4, ipv6, private_ip, public, services }` |

Le module ne dérive rien pour son consommateur : ni « quel LB est l'endpoint de l'API », ni « quel nœud amorce le cluster ». Ces déductions appartiennent à la couche de configuration.

## Tests

Tests natifs en `command = plan` : aucun appel à l'API, aucun secret.

```bash
cd modules/cluster_infra && terraform test
```

Ils couvrent ce qui doit **échouer** : control-plane non HA ou pair, CIDR incohérent, LB sans service, `role` inconnu, pool de plus de 10 machines avec placement group, source de firewall vide, référence DNS inexistante.

La CI rejoue `fmt`, `validate`, `test`, `tflint` et `terraform-docs` à chaque PR, et refuse tout `import` dans un stack.

## Documentation des modules

Chaque module a un `README.md` généré par [terraform-docs](https://terraform-docs.io) depuis ses variables et le bloc d'en-tête de son `main.tf`.

```bash
terraform-docs -c .terraform-docs.yml modules/cluster_infra
```

## Statut

- **Non `apply`-testé** à ce jour ; `plan` valide contre l'API Hetzner.
- **State local** — le backend distant est préparé mais commenté dans `components/terraform/cluster_infra/providers.tf`.
- **DNS** : `dns_records` suppose une zone Hetzner, donc un domaine délégué par des enregistrements NS — ce que beaucoup d'hébergeurs mutualisés interdisent. À défaut, créer l'enregistrement A à la main vers l'IP du LB `ingress`.
- **GPU** : le GEX44 est un serveur dédié (Robot), pas un type Cloud — `hcloud_server` ne peut pas le provisionner. Chemin identifié : vSwitch Robot raccordé au réseau Cloud par un second subnet `type = "vswitch"`.
