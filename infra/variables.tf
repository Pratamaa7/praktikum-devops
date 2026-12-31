variable "image_tag" {
  description = "Tag image Sentra yang dideploy"
  type        = string
  default     = "1.0.0"
}

variable "environments" {
  description = "Environment beserta port aplikasi dan nomor database Redis"
  type = map(object({
    port     = number
    redis_db = number
  }))
  default = {
    staging    = { port = 8081, redis_db = 1 }
    production = { port = 8080, redis_db = 0 }
  }
}
