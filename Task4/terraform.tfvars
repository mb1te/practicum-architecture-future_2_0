cloud_id  = "deleted"
folder_id = "deleted"
zone      = "ru-central1-a"

environment = "prod"

# Network

subnet_cidr_a = "10.0.1.0/24"
subnet_cidr_b = "10.0.2.0/24"
subnet_cidr_d = "10.0.3.0/24"

# PostgreSQL

pg_environment     = "PRODUCTION"
pg_version         = "18"
pg_resource_preset = "s3-c2-m8"
pg_disk_size       = 50

# Kafka

kafka_environment     = "PRODUCTION"
kafka_version         = "4.0"
kafka_brokers_count   = 1
kafka_resource_preset = "s3-c2-m8"
kafka_disk_size       = 100

# Kubernetes

k8s_version        = "1.33"
k8s_node_cores     = 4
k8s_node_memory    = 16
k8s_node_disk_size = 100
k8s_node_min       = 2
k8s_node_max       = 6
k8s_node_initial   = 3
