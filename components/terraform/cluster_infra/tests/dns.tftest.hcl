# Tests du câblage DNS, qui vit dans le composant et non dans le module.
#
#   terraform test   (depuis components/terraform/cluster_infra/)

variables {
  hcloud_token    = "0000000000000000000000000000000000000000000000000000000000000000"
  resource_prefix = "test"

  network = {
    cidr        = "10.0.0.0/16"
    subnet_cidr = "10.0.1.0/24"
  }

  node_pools = {
    masters = {
      role        = "server"
      count       = 3
      server_type = "cx23"
      labels      = { cluster = "test", role = "master" }
    }
  }

  load_balancers = {
    api = {
      type            = "lb11"
      target_selector = "cluster=test,role=master"
      services = {
        kube-api = {
          protocol         = "tcp"
          listen_port      = 6443
          destination_port = 6443
          health_check     = { protocol = "tcp", port = 6443, interval = 10, timeout = 5, retries = 3 }
        }
      }
    }
  }
}

run "sans_dns_declare_aucun_enregistrement" {
  command = plan

  assert {
    condition     = length(hcloud_zone_rrset.this) == 0
    error_message = "`dns_records` vide ne doit produire aucun enregistrement."
  }
}

run "un_enregistrement_pointe_sur_le_load_balancer" {
  command = plan

  variables {
    dns_records = {
      api = {
        zone          = "example.com"
        name          = "api.test"
        load_balancer = "api"
      }
    }
  }

  assert {
    condition     = hcloud_zone_rrset.this["api"].zone == "example.com"
    error_message = "La zone déclarée doit être reprise telle quelle."
  }

  assert {
    condition     = hcloud_zone_rrset.this["api"].type == "A"
    error_message = "Le type par défaut doit être A."
  }

  assert {
    condition     = hcloud_zone_rrset.this["api"].ttl == 60
    error_message = "Le TTL par défaut doit être 60 s, le minimum Hetzner."
  }
}

# Une faute de frappe sur la clé du LB donnerait sinon une erreur d'index de map
# illisible. La precondition doit la rattraper au plan, avec un message utile.
run "un_load_balancer_inexistant_est_refuse" {
  command = plan

  variables {
    dns_records = {
      api = {
        zone          = "example.com"
        name          = "api.test"
        load_balancer = "typo-inexistant"
      }
    }
  }

  expect_failures = [hcloud_zone_rrset.this]
}
