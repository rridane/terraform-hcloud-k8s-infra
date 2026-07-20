# Tests des garde-fous du module.
#
#   terraform test   (depuis modules/cluster_infra/)
#
# `command = plan` : aucun appel à l'API Hetzner, aucune ressource créée.

provider "hcloud" {
  token = "0000000000000000000000000000000000000000000000000000000000000000"
}

variables {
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
}

# --- Le cas nominal doit passer ---------------------------------------------

run "une_configuration_valide_planifie" {
  command = plan

  assert {
    condition     = length(output.nodes) == 3
    error_message = "Trois masters déclarés doivent produire trois entrées dans `nodes`."
  }

  assert {
    condition     = alltrue([for n in output.nodes : n.role == "server"])
    error_message = "Le `role` du pool doit être remonté tel quel dans l'output `nodes`."
  }
}

# --- Règle projet : tous les clusters sont HA -------------------------------

run "un_control_plane_a_un_seul_noeud_est_refuse" {
  command = plan

  variables {
    node_pools = {
      masters = {
        role        = "server"
        count       = 1
        server_type = "cx23"
        labels      = { cluster = "test" }
      }
    }
  }

  expect_failures = [var.node_pools]
}

run "un_nombre_pair_de_masters_est_refuse" {
  command = plan

  variables {
    node_pools = {
      masters = {
        role        = "server"
        count       = 4
        server_type = "cx23"
        labels      = { cluster = "test" }
      }
    }
  }

  expect_failures = [var.node_pools]
}

# Le quorum se compte À TRAVERS les pools, pas pool par pool.
run "le_quorum_additionne_tous_les_pools_server" {
  command = plan

  variables {
    node_pools = {
      masters_a = {
        role        = "server"
        count       = 2
        server_type = "cx23"
        labels      = { cluster = "test" }
      }
      masters_b = {
        role        = "server"
        count       = 1
        server_type = "cx23"
        labels      = { cluster = "test" }
      }
    }
  }

  assert {
    condition     = length(output.nodes) == 3
    error_message = "2 + 1 nœuds `server` répartis sur deux pools forment un quorum valide de 3."
  }
}

# --- Réseau -----------------------------------------------------------------

run "un_subnet_plus_large_que_le_reseau_est_refuse" {
  command = plan

  variables {
    network = {
      cidr        = "10.0.0.0/16"
      subnet_cidr = "10.0.0.0/8"
    }
  }

  expect_failures = [var.network]
}

run "un_cidr_invalide_est_refuse" {
  command = plan

  variables {
    network = {
      cidr        = "pas-un-cidr"
      subnet_cidr = "10.0.1.0/24"
    }
  }

  expect_failures = [var.network]
}

# --- Load Balancers ---------------------------------------------------------

run "un_load_balancer_sans_service_est_refuse" {
  command = plan

  variables {
    load_balancers = {
      api = {
        type            = "lb11"
        target_selector = "cluster=test,role=master"
        services        = {}
      }
    }
  }

  expect_failures = [var.load_balancers]
}

run "un_load_balancer_expose_ses_services" {
  command = plan

  variables {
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

  assert {
    condition     = output.load_balancers["api"].services == tolist(["kube-api"])
    error_message = "L'output `load_balancers` doit lister les services déclarés."
  }
}

# --- Node pools -------------------------------------------------------------

run "un_role_inconnu_est_refuse" {
  command = plan

  variables {
    node_pools = {
      masters = {
        role        = "server"
        count       = 3
        server_type = "cx23"
        labels      = { cluster = "test" }
      }
      bizarre = {
        role        = "controlplane" # ni "server" ni "agent"
        count       = 1
        server_type = "cx23"
        labels      = { cluster = "test" }
      }
    }
  }

  expect_failures = [var.node_pools]
}

# --- Firewalls --------------------------------------------------------------

# `!env ADMIN_CIDR` non défini rend une chaîne vide côté Atmos : le plan doit
# s'arrêter là, pas laisser passer une règle inexploitable jusqu'à l'apply.
run "une_source_vide_est_refusee" {
  command = plan

  variables {
    firewalls = {
      nodes = {
        target_selector = "cluster=test"
        rules = [
          { description = "SSH", direction = "in", protocol = "tcp", port = "22", source_ips = [""] },
        ]
      }
    }
  }

  expect_failures = [var.firewalls]
}

run "une_regle_entrante_sans_source_est_refusee" {
  command = plan

  variables {
    firewalls = {
      nodes = {
        target_selector = "cluster=test"
        rules = [
          { description = "SSH", direction = "in", protocol = "tcp", port = "22" },
        ]
      }
    }
  }

  expect_failures = [var.firewalls]
}

run "des_sources_cidr_valides_passent" {
  command = plan

  variables {
    firewalls = {
      nodes = {
        target_selector = "cluster=test"
        rules = [
          { description = "SSH", direction = "in", protocol = "tcp", port = "22", source_ips = ["203.0.113.10/32", "::/0"] },
          { description = "Intra", direction = "in", protocol = "tcp", port = "1-65535", source_ips = ["10.0.0.0/16"] },
        ]
      }
    }
  }

  assert {
    condition     = length(output.nodes) == 3
    error_message = "Une configuration de firewall valide ne doit rien bloquer."
  }
}

# Un LB privé garde toute sa valeur pour les nœuds (bascule HA sur le réseau
# privé) sans exposer ses ports : les firewalls Hetzner ne s'appliquent pas aux
# Load Balancers, c'est donc le seul levier pour ne pas publier un service.
run "un_load_balancer_peut_etre_prive" {
  command = plan

  variables {
    load_balancers = {
      api = {
        type                    = "lb11"
        target_selector         = "cluster=test,role=master"
        enable_public_interface = false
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

  assert {
    condition     = output.load_balancers["api"].public == false
    error_message = "Le LB doit être signalé comme privé dans les outputs."
  }
}

run "un_load_balancer_est_public_par_defaut" {
  command = plan

  variables {
    load_balancers = {
      ingress = {
        type            = "lb11"
        target_selector = "cluster=test,role=worker"
        services = {
          http = {
            protocol         = "tcp"
            listen_port      = 80
            destination_port = 30080
            health_check     = { protocol = "tcp", port = 30080, interval = 10, timeout = 5, retries = 3 }
          }
        }
      }
    }
  }

  assert {
    condition     = output.load_balancers["ingress"].public == true
    error_message = "Sans mention explicite, un LB reste public — le défaut ne doit pas surprendre."
  }
}
