terraform {
  required_version = ">= 1.5"

  required_providers {
    hcloud = {
      source = "hetznercloud/hcloud"
      # >= 1.54 pour hcloud_zone_rrset.
      version = "~> 1.54"
    }
  }

  # State distant, à activer hors POC (Hetzner Object Storage est compatible S3).
  #
  # backend "s3" {
  #   bucket                      = "tfstate-cluster-infra"
  #   key                         = "administration/terraform.tfstate"
  #   endpoints                   = { s3 = "https://fsn1.your-objectstorage.com" }
  #   region                      = "eu-central-1"
  #   skip_credentials_validation = true
  #   skip_region_validation      = true
  #   skip_requesting_account_id  = true
  #   use_path_style              = true
  # }
}

provider "hcloud" {
  token = var.hcloud_token
}
