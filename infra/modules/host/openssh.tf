resource "tls_private_key" "rsa" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "tls_private_key" "ed25519" {
  algorithm = "ED25519"
}

output "authorized_keys" {
  value = var.type == "remote" ? [var.deploy_key] : []
}

output "host_rsa_key_pub" {
  value     = trimspace(tls_private_key.rsa.public_key_openssh)
  sensitive = true
}

output "host_ed25519_key_pub" {
  value     = trimspace(tls_private_key.ed25519.public_key_openssh)
  sensitive = true
}

output "host_rsa_key" {
  value     = tls_private_key.rsa.private_key_openssh
  sensitive = true
}

output "host_ed25519_key" {
  value     = tls_private_key.ed25519.private_key_openssh
  sensitive = true
}
