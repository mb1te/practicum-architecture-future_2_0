terraform {
  required_providers {
    yandex = {
      source  = "yandex-cloud/yandex"
      version = "~> 0.100"
    }
  }
  required_version = ">= 1.5"
}

provider "yandex" {
  cloud_id  = var.cloud_id
  folder_id = var.folder_id
  zone      = var.zone
}

# Network

resource "yandex_vpc_network" "main" {
  name = "${var.environment}-network"
}

resource "yandex_vpc_subnet" "private_a" {
  name           = "${var.environment}-private-a"
  zone           = "ru-central1-a"
  network_id     = yandex_vpc_network.main.id
  v4_cidr_blocks = [var.subnet_cidr_a]
}

resource "yandex_vpc_subnet" "private_b" {
  name           = "${var.environment}-private-b"
  zone           = "ru-central1-b"
  network_id     = yandex_vpc_network.main.id
  v4_cidr_blocks = [var.subnet_cidr_b]
}

resource "yandex_vpc_subnet" "private_d" {
  name           = "${var.environment}-private-d"
  zone           = "ru-central1-d"
  network_id     = yandex_vpc_network.main.id
  v4_cidr_blocks = [var.subnet_cidr_d]
}

# Clinic DB (Managed PostgreSQL)

resource "yandex_mdb_postgresql_cluster" "clinic_db" {
  name        = "${var.environment}-clinic-db"
  environment = var.pg_environment
  network_id  = yandex_vpc_network.main.id

  config {
    version = var.pg_version
    resources {
      resource_preset_id = var.pg_resource_preset
      disk_type_id       = "network-ssd"
      disk_size          = var.pg_disk_size
    }
  }

  host {
    zone      = "ru-central1-a"
    subnet_id = yandex_vpc_subnet.private_a.id
  }

  host {
    zone      = "ru-central1-b"
    subnet_id = yandex_vpc_subnet.private_b.id
  }
}

resource "yandex_mdb_postgresql_user" "clinic_app" {
  cluster_id = yandex_mdb_postgresql_cluster.clinic_db.id
  name       = "clinic_app"
  password   = var.clinic_db_password
}

resource "yandex_mdb_postgresql_database" "clinic" {
  cluster_id = yandex_mdb_postgresql_cluster.clinic_db.id
  name       = "clinic"
  owner      = yandex_mdb_postgresql_user.clinic_app.name
  depends_on = [yandex_mdb_postgresql_user.clinic_app]
}

# Fintech DB

resource "yandex_mdb_postgresql_cluster" "fintech_db" {
  name        = "${var.environment}-fintech-db"
  environment = var.pg_environment
  network_id  = yandex_vpc_network.main.id

  config {
    version = var.pg_version
    resources {
      resource_preset_id = var.pg_resource_preset
      disk_type_id       = "network-ssd"
      disk_size          = var.pg_disk_size
    }
  }

  host {
    zone      = "ru-central1-a"
    subnet_id = yandex_vpc_subnet.private_a.id
  }

  host {
    zone      = "ru-central1-b"
    subnet_id = yandex_vpc_subnet.private_b.id
  }
}

resource "yandex_mdb_postgresql_user" "fintech_app" {
  cluster_id = yandex_mdb_postgresql_cluster.fintech_db.id
  name       = "fintech_app"
  password   = var.fintech_db_password
}

resource "yandex_mdb_postgresql_database" "fintech" {
  cluster_id = yandex_mdb_postgresql_cluster.fintech_db.id
  name       = "fintech"
  owner      = yandex_mdb_postgresql_user.fintech_app.name
  depends_on = [yandex_mdb_postgresql_user.fintech_app]
}

# Managed Kafka

resource "yandex_mdb_kafka_cluster" "main" {
  name        = "${var.environment}-kafka"
  environment = var.kafka_environment
  network_id  = yandex_vpc_network.main.id

  config {
    version          = var.kafka_version
    brokers_count    = var.kafka_brokers_count
    zones            = ["ru-central1-a", "ru-central1-b", "ru-central1-d"]
    assign_public_ip = false

    kafka {
      resources {
        resource_preset_id = var.kafka_resource_preset
        disk_type_id       = "network-ssd"
        disk_size          = var.kafka_disk_size
      }
    }
  }

  subnet_ids = [
    yandex_vpc_subnet.private_a.id,
    yandex_vpc_subnet.private_b.id,
    yandex_vpc_subnet.private_d.id,
  ]
}

resource "yandex_mdb_kafka_topic" "clinic_events" {
  cluster_id         = yandex_mdb_kafka_cluster.main.id
  name               = "clinic.events"
  partitions         = 3
  replication_factor = 3
}

resource "yandex_mdb_kafka_topic" "fintech_events" {
  cluster_id         = yandex_mdb_kafka_cluster.main.id
  name               = "fintech.events"
  partitions         = 3
  replication_factor = 3
}

resource "yandex_mdb_kafka_topic" "ai_results" {
  cluster_id         = yandex_mdb_kafka_cluster.main.id
  name               = "ai.results"
  partitions         = 3
  replication_factor = 3
}

resource "yandex_mdb_kafka_topic" "pharma_events" {
  cluster_id         = yandex_mdb_kafka_cluster.main.id
  name               = "pharma.events"
  partitions         = 3
  replication_factor = 3
}

# Service Accounts

resource "yandex_iam_service_account" "k8s_sa" {
  name        = "${var.environment}-k8s-sa"
  description = "Service account for Managed Kubernetes cluster"
}

resource "yandex_resourcemanager_folder_iam_binding" "k8s_editor" {
  folder_id = var.folder_id
  role      = "editor"
  members   = ["serviceAccount:${yandex_iam_service_account.k8s_sa.id}"]
}

resource "yandex_iam_service_account" "storage_sa" {
  name        = "${var.environment}-storage-sa"
  description = "Service account for Object Storage access"
}

resource "yandex_resourcemanager_folder_iam_binding" "storage_admin" {
  folder_id = var.folder_id
  role      = "storage.admin"
  members   = ["serviceAccount:${yandex_iam_service_account.storage_sa.id}"]
}

resource "yandex_iam_service_account_static_access_key" "storage_key" {
  service_account_id = yandex_iam_service_account.storage_sa.id
  description        = "Static key for S3-compatible Object Storage access"
}

# Managed Kubernetes

resource "yandex_kubernetes_cluster" "data_platform" {
  name       = "${var.environment}-data-platform"
  network_id = yandex_vpc_network.main.id

  master {
    version = var.k8s_version
    zonal {
      zone      = "ru-central1-a"
      subnet_id = yandex_vpc_subnet.private_a.id
    }
    public_ip = false
  }

  service_account_id      = yandex_iam_service_account.k8s_sa.id
  node_service_account_id = yandex_iam_service_account.k8s_sa.id

  depends_on = [yandex_resourcemanager_folder_iam_binding.k8s_editor]
}

resource "yandex_kubernetes_node_group" "data_platform_nodes" {
  cluster_id = yandex_kubernetes_cluster.data_platform.id
  name       = "${var.environment}-data-nodes"
  version    = var.k8s_version

  instance_template {
    platform_id = "standard-v3"

    resources {
      cores  = var.k8s_node_cores
      memory = var.k8s_node_memory
    }

    boot_disk {
      type = "network-ssd"
      size = var.k8s_node_disk_size
    }

    network_interface {
      subnet_ids = [yandex_vpc_subnet.private_a.id]
      nat        = true
    }
  }

  scale_policy {
    auto_scale {
      min     = var.k8s_node_min
      max     = var.k8s_node_max
      initial = var.k8s_node_initial
    }
  }

  allocation_policy {
    location {
      zone = "ru-central1-a"
    }
  }
}

# Object Storage: Iceberg Lakehouse

resource "yandex_storage_bucket" "iceberg" {
  bucket     = "${var.environment}-iceberg-lakehouse"
  access_key = yandex_iam_service_account_static_access_key.storage_key.access_key
  secret_key = yandex_iam_service_account_static_access_key.storage_key.secret_key

  versioning {
    enabled = true
  }

  lifecycle_rule {
    id      = "abort-multipart"
    enabled = true
    abort_incomplete_multipart_upload_days = 7
  }
}

# Object Storage: ML Object Storage

resource "yandex_storage_bucket" "ml_storage" {
  bucket     = "${var.environment}-ml-object-storage"
  access_key = yandex_iam_service_account_static_access_key.storage_key.access_key
  secret_key = yandex_iam_service_account_static_access_key.storage_key.secret_key

  versioning {
    enabled = true
  }
}
