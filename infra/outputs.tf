output "app_url" {
  description = "Alamat aplikasi per environment"
  value       = { for k, v in var.environments : k => "http://127.0.0.1:${v.app_port}" }
}

output "ssh" {
  description = "Perintah SSH ke server aplikasi (dijalankan dari akar repository)"
  value = { for k, v in var.environments :
  k => "ssh -i .secrets/deploy_ed25519 -p ${v.ssh_port} deploy@127.0.0.1" }
}
