resource "tailscale_tailnet_key" "main" {
  reusable      = true
  preauthorized = true
}

output "tailnet_key" {
  value     = tailscale_tailnet_key.main.key
  sensitive = true
}
