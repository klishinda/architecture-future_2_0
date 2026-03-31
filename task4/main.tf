terraform {
  required_providers {
    null = {
      source  = "hashicorp/null"
      version = "~> 3.0"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.0"
    }
  }
  required_version = ">= 1.3"
}

resource "null_resource" "network" {
  triggers = {
    name = "${var.project}-network"
    cidr = "10.0.0.0/16"
  }
}

resource "null_resource" "subnet_public" {
  triggers = {
    network = null_resource.network.id
    name    = "${var.project}-public"
    cidr    = "10.0.1.0/24"
  }
}

resource "null_resource" "subnet_private" {
  triggers = {
    network = null_resource.network.id
    name    = "${var.project}-private"
    cidr    = "10.0.2.0/24"
  }
}

resource "null_resource" "nat_gateway" {
  triggers = {
    network = null_resource.network.id
    name    = "${var.project}-nat"
    type    = "managed-egress"
  }
}

resource "null_resource" "sg_public" {
  triggers = {
    network  = null_resource.network.id
    name     = "${var.project}-public-sg"
    ingress  = "tcp:80,tcp:443 from 0.0.0.0/0"
  }
}

resource "null_resource" "sg_private" {
  triggers = {
    network  = null_resource.network.id
    name     = "${var.project}-private-sg"
    ingress  = "any from sg:public, any from 10.0.0.0/8"
  }
}

resource "null_resource" "kong" {
  triggers = {
    subnet  = null_resource.subnet_public.id
    sg      = null_resource.sg_public.id
    name    = "${var.project}-kong"
    cores   = "2"
    memory  = "4"
    disk_gb = "30"
    nat     = "true"
  }
}

resource "null_resource" "portal" {
  triggers = {
    subnet  = null_resource.subnet_public.id
    sg      = null_resource.sg_public.id
    name    = "${var.project}-portal"
    cores   = "2"
    memory  = "2"
    disk_gb = "20"
    nat     = "true"
  }
}

resource "null_resource" "keycloak" {
  triggers = {
    subnet  = null_resource.subnet_private.id
    sg      = null_resource.sg_private.id
    name    = "${var.project}-keycloak"
    cores   = "2"
    memory  = "4"
    disk_gb = "30"
  }
}

resource "null_resource" "kafka_disk" {
  triggers = {
    name    = "${var.project}-kafka-data"
    size_gb = tostring(var.kafka_disk_size)
    type    = "network-ssd"
  }
}

resource "null_resource" "kafka" {
  triggers = {
    subnet    = null_resource.subnet_private.id
    sg        = null_resource.sg_private.id
    data_disk = null_resource.kafka_disk.id
    name      = "${var.project}-kafka"
    cores     = tostring(var.kafka_cores)
    memory    = tostring(var.kafka_memory)
    boot_gb   = "30"
  }
}

resource "null_resource" "clickhouse_disk" {
  triggers = {
    name    = "${var.project}-clickhouse-data"
    size_gb = tostring(var.clickhouse_disk_size)
    type    = "network-ssd"
  }
}

resource "null_resource" "clickhouse" {
  triggers = {
    subnet    = null_resource.subnet_private.id
    sg        = null_resource.sg_private.id
    data_disk = null_resource.clickhouse_disk.id
    name      = "${var.project}-clickhouse"
    cores     = tostring(var.clickhouse_cores)
    memory    = tostring(var.clickhouse_memory)
    boot_gb   = "30"
  }
}

resource "null_resource" "mlflow" {
  triggers = {
    subnet  = null_resource.subnet_private.id
    sg      = null_resource.sg_private.id
    name    = "${var.project}-mlflow"
    cores   = "2"
    memory  = "4"
    disk_gb = "50"
  }
}

resource "null_resource" "postgres" {
  triggers = {
    subnet    = null_resource.subnet_private.id
    name      = "${var.project}-postgres"
    preset    = var.pg_preset
    disk_gb   = tostring(var.pg_disk_size)
    version   = "15"
    databases = "fintech,medicine,ai,clinics"
  }
}

resource "local_file" "infra_summary" {
  filename = "${path.module}/infra_state.json"
  content = jsonencode({
    project = var.project
    network = {
      name           = "${var.project}-network"
      public_subnet  = "10.0.1.0/24"
      private_subnet = "10.0.2.0/24"
      nat_gateway    = "managed-egress"
    }
    public_subnet = {
      kong = {
        cores   = 2
        memory  = 4
        disk_gb = 30
        nat     = true
      }
      portal = {
        cores   = 2
        memory  = 2
        disk_gb = 20
        nat     = true
      }
    }
    private_subnet = {
      keycloak = {
        cores   = 2
        memory  = 4
        disk_gb = 30
      }
      kafka = {
        cores        = var.kafka_cores
        memory       = var.kafka_memory
        boot_disk_gb = 30
        data_disk_gb = var.kafka_disk_size
        disk_type    = "network-ssd"
      }
      clickhouse = {
        cores        = var.clickhouse_cores
        memory       = var.clickhouse_memory
        boot_disk_gb = 30
        data_disk_gb = var.clickhouse_disk_size
        disk_type    = "network-ssd"
      }
      mlflow = {
        cores   = 2
        memory  = 4
        disk_gb = 50
      }
    }
    managed_services = {
      postgres = {
        preset    = var.pg_preset
        disk_gb   = var.pg_disk_size
        version   = "15"
        databases = ["fintech", "medicine", "ai", "clinics"]
      }
    }
    manual = {
      snowflake = "external SaaS — configured outside Terraform"
      dns       = "DNS records — managed via registrar or separate pipeline"
      tls       = "TLS certificates — issued via ACME after infrastructure is up"
    }
  })
}
