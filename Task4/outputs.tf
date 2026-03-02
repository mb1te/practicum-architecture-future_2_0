# Network

output "network_id" {
  description = "VPC network ID"
  value       = yandex_vpc_network.main.id
}

output "subnet_ids" {
  description = "Private subnet IDs by zone"
  value = {
    "ru-central1-a" = yandex_vpc_subnet.private_a.id
    "ru-central1-b" = yandex_vpc_subnet.private_b.id
    "ru-central1-d" = yandex_vpc_subnet.private_d.id
  }
}

# PostgreSQL

output "clinic_db_host" {
  description = "Clinic DB PostgreSQL host FQDN"
  value       = yandex_mdb_postgresql_cluster.clinic_db.host[0].fqdn
}

output "clinic_db_name" {
  description = "Clinic database name"
  value       = yandex_mdb_postgresql_database.clinic.name
}

output "fintech_db_host" {
  description = "Fintech DB PostgreSQL host FQDN"
  value       = yandex_mdb_postgresql_cluster.fintech_db.host[0].fqdn
}

output "fintech_db_name" {
  description = "Fintech database name"
  value       = yandex_mdb_postgresql_database.fintech.name
}

# Kafka

output "kafka_cluster_id" {
  description = "Managed Kafka cluster ID"
  value       = yandex_mdb_kafka_cluster.main.id
}

output "kafka_topics" {
  description = "Created Kafka topics"
  value = [
    yandex_mdb_kafka_topic.clinic_events.name,
    yandex_mdb_kafka_topic.fintech_events.name,
    yandex_mdb_kafka_topic.ai_results.name,
    yandex_mdb_kafka_topic.pharma_events.name,
  ]
}

# Kubernetes

output "k8s_cluster_id" {
  description = "Managed Kubernetes cluster ID"
  value       = yandex_kubernetes_cluster.data_platform.id
}

output "k8s_cluster_endpoint" {
  description = "Kubernetes API server endpoint"
  value       = yandex_kubernetes_cluster.data_platform.master[0].internal_v4_endpoint
}

# Object Storage

output "iceberg_bucket_name" {
  description = "Object Storage bucket for Iceberg Lakehouse"
  value       = yandex_storage_bucket.iceberg.bucket
}

output "ml_storage_bucket_name" {
  description = "Object Storage bucket for ML training data and models"
  value       = yandex_storage_bucket.ml_storage.bucket
}

output "storage_access_key" {
  description = "Static access key ID for Object Storage (S3-compatible)"
  value       = yandex_iam_service_account_static_access_key.storage_key.access_key
  sensitive   = true
}

output "storage_secret_key" {
  description = "Static secret key for Object Storage (S3-compatible)"
  value       = yandex_iam_service_account_static_access_key.storage_key.secret_key
  sensitive   = true
}
