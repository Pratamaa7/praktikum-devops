variable "environments" {
  description = "Environment yang disediakan beserta port yang dipublikasikan ke host"
  type = map(object({
    app_port = number
    ssh_port = number
  }))
  default = {
    staging    = { app_port = 8081, ssh_port = 2201 }
    production = { app_port = 8080, ssh_port = 2202 }
  }
}

variable "redis_image" {
  description = "Image Redis dari Docker Hub"
  type        = string
  default     = "redis:7-alpine"
}
