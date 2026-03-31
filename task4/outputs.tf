output "network" {
  value = {
    name           = "${var.project}-network"
    public_subnet  = "10.0.1.0/24"
    private_subnet = "10.0.2.0/24"
  }
}

output "public_instances" {
  value = {
    kong   = { cores = 2, memory_gb = 4, disk_gb = 30, nat = true }
    portal = { cores = 2, memory_gb = 2, disk_gb = 20, nat = true }
  }
}

output "private_instances" {
  value = {
    keycloak   = { cores = 2, memory_gb = 4, disk_gb = 30 }
    kafka      = { cores = var.kafka_cores, memory_gb = var.kafka_memory, data_disk_gb = var.kafka_disk_size }
    clickhouse = { cores = var.clickhouse_cores, memory_gb = var.clickhouse_memory, data_disk_gb = var.clickhouse_disk_size }
    mlflow     = { cores = 2, memory_gb = 4, disk_gb = 50 }
  }
}

output "postgres" {
  value = {
    preset    = var.pg_preset
    disk_gb   = var.pg_disk_size
    version   = "15"
    databases = ["fintech", "medicine", "ai", "clinics"]
  }
}

output "infra_summary_file" {
  value = local_file.infra_summary.filename
}
