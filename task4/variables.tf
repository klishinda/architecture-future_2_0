variable "project" {
  type    = string
  default = "budushchee"
}

variable "kafka_cores" {
  type    = number
  default = 4
}

variable "kafka_memory" {
  type    = number
  default = 8
}

variable "kafka_disk_size" {
  type    = number
  default = 100
}

variable "clickhouse_cores" {
  type    = number
  default = 4
}

variable "clickhouse_memory" {
  type    = number
  default = 16
}

variable "clickhouse_disk_size" {
  type    = number
  default = 200
}

variable "pg_preset" {
  type    = string
  default = "s2.small"
}

variable "pg_disk_size" {
  type    = number
  default = 100
}

variable "pg_user" {
  type    = string
  default = "admin"
}
