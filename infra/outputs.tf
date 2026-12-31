output "file_konfigurasi" {
  description = "File konfigurasi aplikasi yang dikelola"
  value       = { for k, f in local_file.app_env : k => f.filename }
}

output "redis_password" {
  description = "Password Redis per environment"
  value       = { for k, p in random_password.redis : k => p.result }
  sensitive   = true
}
