resource "random_password" "redis" {
  for_each = var.environments
  length   = 24
  special  = false
}

resource "local_file" "app_env" {
  for_each        = var.environments
  filename        = "${path.module}/../deploy/${each.key}/app.env"
  file_permission = "0644"
  content = templatefile("${path.module}/templates/app.env.tftpl", {
    environment = each.key
    port        = each.value.port
    redis_db    = each.value.redis_db
    image       = "sentra:${var.image_tag}"
  })
}

resource "local_sensitive_file" "redis_env" {
  for_each        = var.environments
  filename        = "${path.module}/../deploy/${each.key}/redis.env"
  file_permission = "0600"
  content         = "REDIS_PASSWORD=${random_password.redis[each.key].result}\n"
}
