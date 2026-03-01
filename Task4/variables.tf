# Yandex Cloud

variable "cloud_id" {
  description = "Yandex Cloud ID"
  type        = string
}

variable "folder_id" {
  description = "Yandex Cloud Folder ID"
  type        = string
}

variable "zone" {
  description = "Default availability zone"
  type        = string
  default     = "ru-central1-a"
}

variable "environment" {
  description = "Environment name (prod / staging)"
  type        = string
  default     = "prod"
}

# Network ──────────────────────────────────────────────────────────────────

variable "subnet_cidr_a" {
  description = "CIDR for subnet in zone ru-central1-a"
  type        = string
  default     = "10.0.1.0/24"
}

variable "subnet_cidr_b" {
  description = "CIDR for subnet in zone ru-central1-b"
  type        = string
  default     = "10.0.2.0/24"
}

variable "subnet_cidr_d" {
  description = "CIDR for subnet in zone ru-central1-d"
  type        = string
  default     = "10.0.3.0/24"
}

# PostgreSQL

variable "pg_environment" {
  description = "PostgreSQL cluster environment (PRODUCTION / PRESTABLE)"
  type        = string
  default     = "PRODUCTION"
}

variable "pg_version" {
  description = "PostgreSQL version"
  type        = string
  default     = "18"
}

variable "pg_resource_preset" {
  description = "PostgreSQL host resource preset ID"
  type        = string
  default     = "s3-c2-m8"
}

variable "pg_disk_size" {
  description = "PostgreSQL disk size in GB"
  type        = number
  default     = 50
}

variable "clinic_db_password" {
  description = "Password for clinic_app PostgreSQL user"
  type        = string
  sensitive   = true
}

variable "fintech_db_password" {
  description = "Password for fintech_app PostgreSQL user"
  type        = string
  sensitive   = true
}

# Kafka

variable "kafka_environment" {
  description = "Kafka cluster environment (PRODUCTION / PRESTABLE)"
  type        = string
  default     = "PRODUCTION"
}

variable "kafka_version" {
  description = "Apache Kafka version"
  type        = string
  default     = "4.0"
}

variable "kafka_brokers_count" {
  description = "Number of Kafka brokers per availability zone"
  type        = number
  default     = 1
}

variable "kafka_resource_preset" {
  description = "Kafka broker resource preset ID"
  type        = string
  default     = "s3-c2-m8"
}

variable "kafka_disk_size" {
  description = "Kafka broker disk size in GB"
  type        = number
  default     = 100
}

# Kubernetes

variable "k8s_version" {
  description = "Kubernetes version"
  type        = string
  default     = "1.33"
}

variable "k8s_node_cores" {
  description = "vCPU count per K8S node"
  type        = number
  default     = 4
}

variable "k8s_node_memory" {
  description = "RAM in GB per K8S node"
  type        = number
  default     = 16
}

variable "k8s_node_disk_size" {
  description = "Boot disk size in GB per K8S node"
  type        = number
  default     = 100
}

variable "k8s_node_min" {
  description = "Minimum number of K8S nodes (autoscale)"
  type        = number
  default     = 2
}

variable "k8s_node_max" {
  description = "Maximum number of K8S nodes (autoscale)"
  type        = number
  default     = 6
}

variable "k8s_node_initial" {
  description = "Initial number of K8S nodes"
  type        = number
  default     = 3
}
