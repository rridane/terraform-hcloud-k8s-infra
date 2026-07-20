# Tests unitaires du placement group.
#
#   terraform test   (depuis modules/sub_modules/node-pool/)
#
# `command = plan` : aucun appel à l'API Hetzner, aucune ressource créée.
# Le token n'a besoin que d'avoir le bon format (64 caractères).

provider "hcloud" {
  token = "0000000000000000000000000000000000000000000000000000000000000000"
}

variables {
  name_prefix = "test-pool"
  server_type = "cx23"
  image       = "ubuntu-24.04"
  location    = "fsn1"
  network_id  = "1"
  labels      = { cluster = "test" }
}

run "un_pool_vide_ne_laisse_pas_de_placement_group_orphelin" {
  command = plan

  variables {
    node_count      = 0
    placement_group = true
  }

  assert {
    condition     = length(hcloud_placement_group.this) == 0
    error_message = "Un pool à count = 0 ne doit créer aucun placement group, même avec placement_group = true."
  }

  assert {
    condition     = length(hcloud_server.this) == 0
    error_message = "Un pool à count = 0 ne doit créer aucune machine."
  }
}

run "un_pool_peuple_cree_son_placement_group" {
  command = plan

  variables {
    node_count      = 3
    placement_group = true
  }

  assert {
    condition     = length(hcloud_placement_group.this) == 1
    error_message = "Un pool avec placement_group = true doit créer exactement un placement group."
  }

  assert {
    condition     = length(hcloud_server.this) == 3
    error_message = "Le pool doit créer autant de machines que node_count."
  }
}

run "sans_placement_group_aucun_nest_cree" {
  command = plan

  variables {
    node_count      = 3
    placement_group = false
  }

  assert {
    condition     = length(hcloud_placement_group.this) == 0
    error_message = "placement_group = false ne doit créer aucun placement group."
  }
}

run "les_machines_sont_nommees_prefixe_index" {
  command = plan

  variables {
    node_count      = 2
    placement_group = false
  }

  assert {
    condition     = hcloud_server.this[0].name == "test-pool-0" && hcloud_server.this[1].name == "test-pool-1"
    error_message = "Le format de nom <name_prefix>-<index> n'est pas respecté."
  }
}

# Hetzner limite un placement group à 10 serveurs. La precondition doit échouer
# AU PLAN, pas au milieu de l'apply.
run "au_dela_de_dix_machines_le_plan_echoue" {
  command = plan

  variables {
    node_count      = 15
    placement_group = true
  }

  expect_failures = [hcloud_placement_group.this]
}
