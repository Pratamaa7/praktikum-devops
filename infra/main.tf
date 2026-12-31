# ======================================================================
# Bagian A - jaringan dan penyimpanan data per environment (JOB 1)
# ======================================================================
resource "docker_image" "redis" {
  name         = var.redis_image
  keep_locally = true
}

resource "docker_network" "env" {
  for_each = var.environments
  name     = "sentra-${each.key}"
}

resource "docker_volume" "redis" {
  for_each = var.environments
  name     = "sentra-${each.key}-redis"
}

resource "docker_container" "redis" {
  for_each = var.environments
  name     = "sentra-${each.key}-redis"
  image    = docker_image.redis.image_id
  command  = ["redis-server", "--appendonly", "yes"]
  restart  = "unless-stopped"

  networks_advanced {
    name    = docker_network.env[each.key].name
    aliases = ["redis"]
  }

  volumes {
    volume_name    = docker_volume.redis[each.key].name
    container_path = "/data"
  }
}

# ======================================================================
# Bagian B - server aplikasi yang akan dikonfigurasi Ansible (JOB 2)
# ======================================================================
resource "tls_private_key" "deploy" {
  algorithm = "ED25519"
}

resource "local_sensitive_file" "deploy_key" {
  filename             = "${path.module}/../.secrets/deploy_ed25519"
  content              = tls_private_key.deploy.private_key_openssh
  file_permission      = "0600"
  directory_permission = "0700"
}

resource "docker_image" "node" {
  name = "sentra-node:1.0"
  build {
    context = "${path.module}/node"
  }
  triggers = {
    dockerfile = filesha1("${path.module}/node/Dockerfile")
  }
}

resource "docker_container" "app" {
  for_each = var.environments
  name     = "sentra-${each.key}-app"
  hostname = "sentra-${each.key}"
  image    = docker_image.node.image_id
  restart  = "unless-stopped"

  networks_advanced {
    name = docker_network.env[each.key].name
  }

  ports {
    internal = 5000
    external = each.value.app_port
    ip       = "127.0.0.1"
  }

  ports {
    internal = 22
    external = each.value.ssh_port
    ip       = "127.0.0.1"
  }

  upload {
    content = tls_private_key.deploy.public_key_openssh
    file    = "/home/deploy/.ssh/authorized_keys"
  }
}

# Inventory Ansible dibuat dari data yang sama dengan infrastruktur
resource "local_file" "inventory" {
  filename        = "${path.module}/../ansible/inventory.ini"
  file_permission = "0644"
  content = templatefile("${path.module}/templates/inventory.ini.tftpl", {
    environments = var.environments
    key_file     = "../.secrets/deploy_ed25519"
  })
}
