output "id" {
  description = "Identifier of the load balancer (primary cross-module reference)."
  value       = cloudflare_load_balancer.this.id
}

output "zone_id" {
  description = "Zone the load balancer belongs to (echoed for composition)."
  value       = var.zone_id
}

output "name" {
  description = "The DNS hostname associated with the load balancer."
  value       = cloudflare_load_balancer.this.name
}

output "enabled" {
  description = "Whether the load balancer is enabled."
  value       = cloudflare_load_balancer.this.enabled
}

output "proxied" {
  description = "Whether the hostname is proxied (orange-clouded) through Cloudflare."
  value       = cloudflare_load_balancer.this.proxied
}
